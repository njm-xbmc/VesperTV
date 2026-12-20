// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
// VesperTV's own file: GNU GPL v3 with the App Store exception, not BSD (see
// LICENSE-VESPERTV.md in the video_player_android folder).

package io.flutter.plugins.videoplayer;

import android.util.Log;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.annotation.OptIn;
import androidx.annotation.VisibleForTesting;
import androidx.media3.common.util.UnstableApi;
import androidx.media3.datasource.okhttp.OkHttpDataSource;
import java.net.InetAddress;
import java.net.UnknownHostException;
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.TimeUnit;
import okhttp3.Dns;
import okhttp3.HttpUrl;
import okhttp3.OkHttpClient;
import okhttp3.dnsoverhttps.DnsOverHttps;

/**
 * VesperTV patch: the playlist's DNS (owner, 2026-12-04, from Nuvio One's list: "DNS choice"). A
 * provider's name that the viewer's internet provider won't find (or answers with a block page)
 * is looked up through Cloudflare's or Google's DNS over HTTPS instead. Dart puts the reserved
 * header {@link #HEADER} on the stream ({@code cloudflare}, {@code google}, or {@code auto}: the
 * system's answer first, then Cloudflare, then Google); it is taken out before any request.
 * Without it nothing changes: the player keeps media3's DefaultHttpDataSource.
 *
 * <p>Each choice falls back to the other service when its own can't answer: Android 7 and 8 don't
 * trust Cloudflare's certificate.
 */
@OptIn(markerClass = UnstableApi.class)
final class StreamDns {
  static final String HEADER = "X-VesperTV-DNS";
  private static final String TAG = "StreamDns";

  enum Kind {
    CLOUDFLARE,
    GOOGLE,
    AUTO,
    /** B2B VESPER TV: another listed or typed service, described by {@link #spec}. */
    CUSTOM
  }

  final Kind kind;

  /** {@code doh|<link>|<ip,ip>} or {@code udp|<ip>:<port>} (CUSTOM only). */
  @Nullable final String spec;

  private StreamDns(Kind kind) {
    this(kind, null);
  }

  private StreamDns(Kind kind, @Nullable String spec) {
    this.kind = kind;
    this.spec = spec;
  }

  /** Removes {@link #HEADER} from {@code headers} (any case) and reads it; null without one. */
  @Nullable
  static StreamDns take(@NonNull Map<String, String> headers) {
    String raw = null;
    for (String name : new ArrayList<>(headers.keySet())) {
      if (name.equalsIgnoreCase(HEADER)) raw = headers.remove(name);
    }
    if (raw == null) return null;
    String trimmed = raw.trim();
    if (trimmed.startsWith("doh|https://") || trimmed.startsWith("udp|")) {
      return new StreamDns(Kind.CUSTOM, trimmed);
    }
    switch (trimmed.toLowerCase(Locale.ROOT)) {
      case "cloudflare":
        return new StreamDns(Kind.CLOUDFLARE);
      case "google":
        return new StreamDns(Kind.GOOGLE);
      case "auto":
        return new StreamDns(Kind.AUTO);
      default:
        return null;
    }
  }

  /** The stream's data source: OkHttp with this DNS, the same agent, headers and timeouts. */
  @NonNull
  OkHttpDataSource.Factory dataSourceFactory(
      @Nullable String userAgent, @NonNull Map<String, String> headers) {
    OkHttpDataSource.Factory factory = new OkHttpDataSource.Factory(kind == Kind.CUSTOM ? custom(spec) : client(kind));
    if (userAgent != null) factory.setUserAgent(userAgent);
    if (!headers.isEmpty()) factory.setDefaultRequestProperties(headers);
    return factory;
  }

  /** One client per choice: its connections and the DNS answers are shared by every stream. */
  private static final Map<Kind, OkHttpClient> clients = new EnumMap<>(Kind.class);

  @NonNull
  static synchronized OkHttpClient client(@NonNull Kind kind) {
    OkHttpClient client = clients.get(kind);
    if (client != null) return client;
    client =
        new OkHttpClient.Builder()
            .dns(dnsFor(kind))
            // media3's DefaultHttpDataSource: 8 s to connect; reads wait like HttpVideoAsset's.
            .connectTimeout(8, TimeUnit.SECONDS)
            .readTimeout(HttpVideoAsset.LIVE_READ_TIMEOUT_MS, TimeUnit.MILLISECONDS)
            .followRedirects(true)
            // setAllowCrossProtocolRedirects(true) on the default source.
            .followSslRedirects(true)
            .build();
    clients.put(kind, client);
    return client;
  }

  private static final Map<String, OkHttpClient> customClients = new java.util.HashMap<>();

  /** One client per typed / listed service. */
  @NonNull
  static synchronized OkHttpClient custom(@NonNull String spec) {
    OkHttpClient client = customClients.get(spec);
    if (client != null) return client;
    client =
        new OkHttpClient.Builder()
            .dns(chain(spec, customDns(spec), cloudflare(), google()))
            .connectTimeout(8, TimeUnit.SECONDS)
            .readTimeout(HttpVideoAsset.LIVE_READ_TIMEOUT_MS, TimeUnit.MILLISECONDS)
            .followRedirects(true)
            .followSslRedirects(true)
            .build();
    customClients.put(spec, client);
    return client;
  }

  private static Dns customDns(String spec) {
    String[] parts = spec.split("\\|", -1);
    if (parts.length >= 2 && parts[0].equals("doh")) {
      List<InetAddress> hosts = new ArrayList<>();
      if (parts.length >= 3) {
        for (String ip : parts[2].split(",")) {
          InetAddress a = literal(ip.trim());
          if (a != null) hosts.add(a);
        }
      }
      DnsOverHttps.Builder b =
          new DnsOverHttps.Builder().client(bootstrap()).url(HttpUrl.get(parts[1])).includeIPv6(false);
      if (!hosts.isEmpty()) b.bootstrapDnsHosts(hosts);
      return b.build();
    }
    if (parts.length >= 2 && parts[0].equals("udp")) {
      String addr = parts[1];
      int port = 53;
      int colon = addr.lastIndexOf(':');
      if (colon > 0) {
        try {
          port = Integer.parseInt(addr.substring(colon + 1));
        } catch (NumberFormatException e) {
          port = 53;
        }
        addr = addr.substring(0, colon);
      }
      InetAddress server = literal(addr);
      if (server != null) return new UdpDns(server, port);
    }
    return Dns.SYSTEM;
  }

  /** An IPv4 literal ("9.9.9.9") as an address, without any lookup. */
  @Nullable
  private static InetAddress literal(String ip) {
    String[] p = ip.split("\\.");
    if (p.length != 4) return null;
    byte[] b = new byte[4];
    try {
      for (int i = 0; i < 4; i++) {
        int v = Integer.parseInt(p[i]);
        if (v < 0 || v > 255) return null;
        b[i] = (byte) v;
      }
      return InetAddress.getByAddress(b);
    } catch (NumberFormatException | UnknownHostException e) {
      return null;
    }
  }

  /** Plain DNS over UDP to one server: A records only. */
  static final class UdpDns implements Dns {
    private final InetAddress server;
    private final int port;

    UdpDns(InetAddress server, int port) {
      this.server = server;
      this.port = port;
    }

    @NonNull
    @Override
    public List<InetAddress> lookup(@NonNull String host) throws UnknownHostException {
      InetAddress literal = literal(host);
      if (literal != null) return java.util.Collections.singletonList(literal);
      int id = new java.util.Random().nextInt(0xffff);
      byte[] query = query(host, id);
      try (java.net.DatagramSocket socket = new java.net.DatagramSocket()) {
        socket.setSoTimeout(3000);
        for (int attempt = 0; attempt < 2; attempt++) {
          socket.send(new java.net.DatagramPacket(query, query.length, server, port));
          byte[] buf = new byte[1500];
          java.net.DatagramPacket in = new java.net.DatagramPacket(buf, buf.length);
          try {
            while (true) {
              socket.receive(in);
              if (in.getLength() >= 2 && (((buf[0] & 0xff) << 8) | (buf[1] & 0xff)) == id) break;
            }
          } catch (java.net.SocketTimeoutException e) {
            continue;
          }
          List<InetAddress> out = answer(buf, in.getLength());
          if (!out.isEmpty()) return out;
          break;
        }
      } catch (java.io.IOException e) {
        throw new UnknownHostException(host + ": " + e);
      }
      throw new UnknownHostException(host);
    }

    static byte[] query(String host, int id) {
      java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream();
      b.write(id >> 8 & 0xff);
      b.write(id & 0xff);
      byte[] head = {0x01, 0x00, 0, 1, 0, 0, 0, 0, 0, 0};
      b.write(head, 0, head.length);
      for (String label : host.split("\\.")) {
        if (label.isEmpty()) continue;
        byte[] l = label.getBytes(java.nio.charset.StandardCharsets.UTF_8);
        int n = Math.min(l.length, 63);
        b.write(n);
        b.write(l, 0, n);
      }
      byte[] tail = {0, 0, 1, 0, 1};
      b.write(tail, 0, tail.length);
      return b.toByteArray();
    }

    private static int u16(byte[] m, int i) {
      return ((m[i] & 0xff) << 8) | (m[i + 1] & 0xff);
    }

    private static int skipName(byte[] m, int i, int n) {
      while (i < n) {
        int len = m[i] & 0xff;
        if (len == 0) return i + 1;
        if ((len & 0xc0) == 0xc0) return i + 2;
        i += len + 1;
      }
      return i;
    }

    static List<InetAddress> answer(byte[] m, int n) {
      List<InetAddress> out = new ArrayList<>();
      if (n < 12) return out;
      int qd = u16(m, 4), an = u16(m, 6), i = 12;
      for (int q = 0; q < qd && i < n; q++) i = skipName(m, i, n) + 4;
      for (int a = 0; a < an && i < n; a++) {
        i = skipName(m, i, n);
        if (i + 10 > n) break;
        int type = u16(m, i), len = u16(m, i + 8);
        i += 10;
        if (type == 1 && len == 4 && i + 4 <= n) {
          try {
            out.add(InetAddress.getByAddress(new byte[] {m[i], m[i + 1], m[i + 2], m[i + 3]}));
          } catch (UnknownHostException e) {
            // four bytes: never thrown
          }
        }
        i += len;
      }
      return out;
    }
  }

  private static OkHttpClient bootstrap;

  private static synchronized OkHttpClient bootstrap() {
    if (bootstrap == null) {
      bootstrap =
          new OkHttpClient.Builder()
              .connectTimeout(5, TimeUnit.SECONDS)
              .readTimeout(5, TimeUnit.SECONDS)
              .build();
    }
    return bootstrap;
  }

  private static Dns cloudflare;
  private static Dns google;

  private static synchronized Dns cloudflare() {
    if (cloudflare == null) {
      cloudflare =
          doh("https://cloudflare-dns.com/dns-query", new byte[] {1, 1, 1, 1}, new byte[] {1, 0, 0, 1});
    }
    return cloudflare;
  }

  private static synchronized Dns google() {
    if (google == null) {
      google =
          doh("https://dns.google/dns-query", new byte[] {8, 8, 8, 8}, new byte[] {8, 8, 4, 4});
    }
    return google;
  }

  /** DNS over HTTPS to [url], reached by its own addresses (no system lookup for it). */
  private static Dns doh(String url, byte[]... bootstrapIps) {
    List<InetAddress> hosts = new ArrayList<>();
    for (byte[] ip : bootstrapIps) {
      try {
        hosts.add(InetAddress.getByAddress(ip));
      } catch (UnknownHostException e) {
        // A literal address: never thrown.
      }
    }
    return new DnsOverHttps.Builder()
        .client(bootstrap())
        .url(HttpUrl.get(url))
        .bootstrapDnsHosts(hosts)
        .includeIPv6(false)
        .build();
  }

  private static Dns dnsFor(Kind kind) {
    switch (kind) {
      case CLOUDFLARE:
        return chain("cloudflare", cloudflare(), google());
      case GOOGLE:
        return chain("google", google(), cloudflare());
      default:
        return chain("auto", Dns.SYSTEM, cloudflare(), google());
    }
  }

  /** The first of [order] that finds the host. */
  @VisibleForTesting
  static Dns chain(String name, Dns... order) {
    return host -> {
      UnknownHostException last = null;
      for (int i = 0; i < order.length; i++) {
        try {
          List<InetAddress> found = order[i].lookup(host);
          if (!found.isEmpty()) {
            if (i > 0) Log.i(TAG, name + ": found by fallback " + i);
            return found;
          }
        } catch (UnknownHostException e) {
          last = e;
        } catch (RuntimeException e) {
          // DnsOverHttps can throw on a broken answer: the next one tries.
          last = new UnknownHostException(host + ": " + e);
        }
      }
      Log.w(TAG, name + ": no DNS found the stream's host");
      throw last != null ? last : new UnknownHostException(host);
    };
  }
}
