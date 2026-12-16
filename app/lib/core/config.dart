/// Configuração passada na compilação:
/// `flutter run --dart-define=API_URL=http://10.0.2.2:5163`
///
/// 10.0.2.2 é o "localhost" do computador visto de dentro do emulador Android.
class Config {
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:5163',
  );
}
