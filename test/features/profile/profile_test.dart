import 'package:catatin_app/features/profile/domain/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Profile p(String name) => Profile(id: 'u', fullName: name, email: 'e');

  test('initials', () {
    expect(p('abdul karim rahman').initials, 'AK');
    expect(p('Budi').initials, 'B');
    expect(p('  ').initials, '?');
    expect(p('  siti   nur ').initials, 'SN');
  });
}
