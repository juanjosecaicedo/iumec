import '../../domain/entities/kids/kid_checkin.dart';
import '../../domain/entities/kids/kid_child.dart';
import '../../domain/entities/kids/kid_pickup_person.dart';
import '../../domain/entities/kids/kid_service.dart';

typedef Json = Map<String, dynamic>;

Json _attrs(Json json) => json['attributes'] is Json ? json['attributes'] as Json : json;
Json _data(Json json) => json['data'] is Json ? json['data'] as Json : json;
int _int(dynamic raw) => raw is num ? raw.toInt() : int.tryParse('${raw ?? ''}') ?? 0;
int? _intOrNull(dynamic raw) => raw == null ? null : _int(raw);
String? _str(dynamic raw) => raw == null || '$raw'.isEmpty ? null : '$raw';
DateTime? _date(dynamic raw) => raw == null ? null : DateTime.tryParse('$raw');
List<Json> _list(dynamic raw) => (raw as List<dynamic>? ?? const []).whereType<Json>().toList();

/// Parses the member check-in endpoints of the API.
abstract final class KidsCheckinModels {
  static KidsFamily family(Json body) {
    final data = _data(body);
    return KidsFamily(
      name: _str((data['family'] as Json?)?['name']) ?? '',
      children: _list(data['children']).map(child).toList(),
    );
  }

  static KidChild child(Json json) => KidChild(
        id: _int(json['id']),
        firstName: _str(json['first_name']) ?? '',
        fullName: _str(json['full_name']) ?? '',
        birthDate: _date(json['birth_date']),
        ageMonths: _intOrNull(json['age_months']),
        allergies: _str(json['allergies']),
        medicalNotes: _str(json['medical_notes']),
        suggestedRoom: _str((json['suggested_room'] as Json?)?['name']),
      );

  static KidsServices services(Json body) {
    final data = _data(body);
    return KidsServices(
      allowPrecheckin: data['allow_precheckin'] == true,
      services: _list(data['services'])
          .map((s) => KidService(id: _int(s['id']), name: _str(s['name']) ?? '', startTime: _str(s['start_time']) ?? ''))
          .toList(),
    );
  }

  static KidCheckinPass pass(Json json) {
    final a = _attrs(json);
    return KidCheckinPass(
      id: _int(json['id']),
      serviceName: _str((a['service'] as Json?)?['name']),
      pickupCode: _str(a['pickup_code']) ?? '',
      qrToken: _str(a['qr_token']) ?? '',
      items: _list(a['checkins']).map(_item).toList(),
    );
  }

  static List<KidCheckinPass> passes(Json body) => _list(body['data']).map(pass).toList();

  static KidCheckinItem _item(Json json) => KidCheckinItem(
        id: _int(json['id']),
        childName: _str((json['child'] as Json?)?['full_name']) ?? '',
        roomName: _str((json['room'] as Json?)?['name']),
        status: _str(json['status']) ?? 'pre_checked',
        statusLabel: _str(json['status_label']) ?? '',
        pickedUpBy: _str(json['picked_up_by_name']),
        alert: json['open_alert'] is Json ? alert(json['open_alert'] as Json) : null,
      );

  static KidAlert alert(Json json) {
    final a = _attrs(json);
    return KidAlert(
      id: _int(a['id'] ?? json['id']),
      reason: _str(a['reason']) ?? 'other',
      reasonLabel: _str(a['reason_label']) ?? '',
      message: _str(a['message']),
      status: _str(a['status']) ?? 'sent',
      respondedBy: _str(a['responded_by']),
    );
  }

  static KidPickupPerson person(Json json) {
    final a = _attrs(json);
    return KidPickupPerson(
      id: _int(json['id']),
      name: _str(a['name']) ?? '',
      relationship: _str(a['relationship']),
      isGuardian: a['is_guardian'] == true,
      hasPhoto: a['has_photo'] == true,
      documentLast4: _str(a['document_last4']),
      expiresAt: _date(a['expires_at']),
    );
  }

  static List<KidPickupPerson> people(Json body) => _list(body['data']).map(person).toList();
}
