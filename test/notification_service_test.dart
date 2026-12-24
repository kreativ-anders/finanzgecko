// Gherkin: gherkin/notifications.feature
import 'package:finanzgecko/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a name is shown as written, never as markup (Linux)', () {
    const name = "<b>Gold</b> & <a href='https://example.com'>Link</a>";

    expect(
      escapeNotificationMarkup('Fällig: $name'),
      "Fällig: &lt;b&gt;Gold&lt;/b&gt; &amp; &lt;a href='https://example.com'&gt;Link&lt;/a&gt;",
    );
  });

  test('plain names stay unchanged', () {
    expect(escapeNotificationMarkup('Tagesgeld, ETF-Depot'), 'Tagesgeld, ETF-Depot');
  });
}
