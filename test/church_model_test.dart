import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/church_model.dart';

void main() {
  group('ChurchModel.fromJson', () {
    test('should correctly parse logoUrl when logo is present in attributes', () {
      final json = {
        "id": "1",
        "type": "churches",
        "attributes": {
          "name": "Oficina Nacional IUMEC",
          "logo_id": 9,
          "logo": {
            "data": {
              "id": "9",
              "type": "files",
              "attributes": {
                "name": "logo1.png",
                "original_name": "logo1.png",
                "file_type": "image/jpeg",
                "file_extension": "png",
                "size": 111689,
                "path": "iumec/2026/08/19/kbNIqq6GvwEp6zmAx1lKWHhaqoCVmzIP-logo1.png",
                "url": "https://church-managment.s3.us-east-2.amazonaws.com/iumec/iumec/2026/08/19/kbNIqq6GvwEp6zmAx1lKWHhaqoCVmzIP-logo1.png?test=123",
                "folder_id": 2,
                "owner_church_id": 1,
                "created_at": "hace 1 semana",
                "updated_at": "2026-08-19 16:12:04"
              }
            }
          },
          "type": "church",
          "city": "Cali",
          "color": "#10B981"
        }
      };

      final model = ChurchModel.fromJson(json);

      expect(model.id, '1');
      expect(model.name, 'Oficina Nacional IUMEC');
      expect(
        model.logoUrl,
        'https://church-managment.s3.us-east-2.amazonaws.com/iumec/iumec/2026/08/19/kbNIqq6GvwEp6zmAx1lKWHhaqoCVmzIP-logo1.png?test=123',
      );
    });

    test('should parse logoUrl as null when logo_id is null', () {
      final json = {
        "id": "4",
        "type": "churches",
        "attributes": {
          "name": "IUMEC Guachené",
          "logo_id": null,
          "type": "church",
          "city": "Guachené",
          "color": "#10B981"
        }
      };

      final model = ChurchModel.fromJson(json);

      expect(model.id, '4');
      expect(model.name, 'IUMEC Guachené');
      expect(model.logoUrl, isNull);
    });
  });
}
