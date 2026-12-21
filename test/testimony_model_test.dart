import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/testimony_model.dart';

void main() {
  test('a testimony from the shared wall carries its church', () {
    final testimony = TestimonyModel.fromJson({
      'id': '5',
      'attributes': {
        'church_id': 2,
        'title': 'Dios proveyó',
        'content': 'Conseguí trabajo.',
        'status': 'approved',
        'church': {'id': 2, 'name': 'Iglesia Norte'},
      },
    });

    expect(testimony.churchName, 'Iglesia Norte');
    expect(testimony.status, 'approved');
  });

  test('without the shared wall there is no church label', () {
    final testimony = TestimonyModel.fromJson({
      'id': '6',
      'attributes': {'church_id': 1, 'title': 'Sanidad', 'content': 'Gracias.', 'status': 'pending'},
    });

    expect(testimony.churchName, isNull);
  });
}
