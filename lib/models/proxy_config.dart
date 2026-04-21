class ProxyConfig {
  final String host;
  final int port;
  final String? username;
  final String? password;
  final ProxyType type;
  final List<String> includedApps;
  final List<String> excludedApps;
  final bool isWhiteListMode; // true - только выбранные, false - всё кроме выбранных

  ProxyConfig({
    required this.host,
    required this.port,
    this.username,
    this.password,
    this.type = ProxyType.socks5,
    this.includedApps = const [],
    this.excludedApps = const [],
    this.isWhiteListMode = true,
  });

  Map<String, dynamic> toJson() => {
        'host': host,
        'port': port,
        'username': username,
        'password': password,
        'type': type.name,
        'includedApps': includedApps,
        'excludedApps': excludedApps,
        'isWhiteListMode': isWhiteListMode,
      };
}

enum ProxyType { socks5, http, vless }
