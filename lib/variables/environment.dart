class Environment {
  // 👉 Para emulador de Android usa 10.0.2.2
  static const String apiUrl = 'https://jarciplas-back.onrender.com/api/';

  // 👉 Si usas celular real en misma red WiFi, cámbialo por la IP de tu PC
  // static const String apiUrl = 'http://192.168.1.100:3001/api/';

  static const FeatureFlags featureFlags = FeatureFlags();
}

class FeatureFlags {
  const FeatureFlags();

  final bool enableNewFeature = false;
}

void main() {
  print(Environment.apiUrl); // http://10.0.2.2:3001/api/
  print(Environment.featureFlags.enableNewFeature); // false
}
