import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/models/member_settings_model.dart';
import 'package:iumec/data/repositories/member_settings_repository_impl.dart';
import 'package:iumec/data/sources/remote/member_settings_remote_data_source.dart';
import 'package:iumec/domain/entities/member_contact_field.dart';
import 'package:iumec/domain/entities/member_profile_changes.dart';
import 'package:iumec/domain/entities/member_settings.dart';
import 'package:iumec/domain/usecases/add_family_member_usecase.dart';
import 'package:iumec/domain/usecases/confirm_member_contact_change_usecase.dart';
import 'package:iumec/domain/usecases/get_member_full_profile_usecase.dart';
import 'package:iumec/domain/usecases/remove_family_member_usecase.dart';
import 'package:iumec/domain/usecases/request_member_contact_change_usecase.dart';
import 'package:iumec/domain/usecases/update_member_preferences_usecase.dart';
import 'package:iumec/domain/usecases/update_member_profile_usecase.dart';
import 'package:iumec/presentation/providers/member_settings_provider.dart';
import 'package:iumec/presentation/widgets/member_settings/member_profile_body.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  test('MemberSettingsRemoteDataSource handles profile, preferences, and family',
      () async {
    final client = MockClient((req) async {
      if (req.url.path == '/api/v1/public/member/profile' &&
          req.method == 'GET') {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '7',
              'type': 'member_profiles',
              'attributes': {
                'id': 7,
                'first_name': 'Laura',
                'last_name': 'Méndez',
                'full_name': 'Laura Méndez',
                'document_number': '100200300',
                'email': 'laura@test.com',
                'church': {'id': 1, 'name': 'IUMEC Central'},
                'preferences': {
                  'notify_push': true,
                  'notify_whatsapp': false,
                  'notify_email': true,
                  'show_birthday_in_community': true,
                  'preferred_language': 'es',
                },
                'family': {
                  'id': 2,
                  'name': 'Familia Méndez',
                  'members': [
                    {
                      'id': 1,
                      'member_id': 7,
                      'relationship': 'head',
                      'member': {'id': 7, 'full_name': 'Laura Méndez'},
                    },
                  ],
                },
              },
            },
          }),
          200,
        );
      }
      if (req.url.path == '/api/v1/public/member/profile/preferences') {
        return http.Response(
          jsonEncode({
            'data': {
              'notify_push': false,
              'notify_whatsapp': true,
              'notify_email': true,
              'show_birthday_in_community': false,
              'preferred_language': 'en',
            },
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'data': {
            'id': 2,
            'name': 'Familia Méndez',
            'members': [
              {
                'id': 1,
                'member_id': 7,
                'relationship': 'head',
                'member': {'id': 7, 'full_name': 'Laura Méndez'},
              },
              {
                'id': 2,
                'member_id': 8,
                'relationship': 'spouse',
                'member': {'id': 8, 'full_name': 'Pedro Méndez'},
              },
            ],
          },
        }),
        201,
      );
    });

    final ds = MemberSettingsRemoteDataSource(client);
    final profile = await ds.getProfile(memberId: 7);
    expect(profile, isA<MemberFullProfileModel>());
    expect(profile.fullName, 'Laura Méndez');
    expect(profile.preferences.notifyWhatsapp, isFalse);
    expect(profile.family?.members.length, 1);

    final updatedPrefs = await ds.updatePreferences(
      memberId: 7,
      preferences: const MemberPreferences(
        notifyPush: false,
        preferredLanguage: 'en',
      ),
    );
    expect(updatedPrefs.notifyPush, isFalse);
    expect(updatedPrefs.preferredLanguage, 'en');

    final fam = await ds.addFamilyMember(
      memberId: 7,
      targetDocumentNumber: '999888',
      relationship: 'spouse',
    );
    expect(fam.members.length, 2);
  });

  test(
      'MemberFullProfileModel parses structured emergency_contact object with null phone/relationship and null family and updates cleanly',
      () async {
    const rawPayload = '''
{
    "data": {
        "id": "9",
        "type": "member_profiles",
        "attributes": {
            "id": 9,
            "first_name": "Juan José",
            "last_name": "Caicedo",
            "full_name": "Juan José Caicedo",
            "document_type": "national_id",
            "document_number": "1112495038",
            "email": "juanjosecaicedo6@gmail.com",
            "phone": "3235121557",
            "address": "Calle 9 a #3-22",
            "birth_date": "1998-08-13",
            "marital_status": "single",
            "emergency_contact": {
                "name": "Karol Liceth Mina",
                "phone": null,
                "relationship": null
            },
            "membership_date": "2026-06-04",
            "status": "active",
            "color": "#10B981",
            "church_id": 4,
            "church": {
                "id": 4,
                "name": "IUMEC Guachené"
            },
            "preferences": {
                "notify_push": true,
                "notify_whatsapp": true,
                "notify_email": true,
                "show_birthday_in_community": true,
                "preferred_language": "es"
            },
            "family": null
        }
    }
}
''';

    Map<String, dynamic>? capturedPatchBody;

    final client = MockClient((req) async {
      if (req.url.path == '/api/v1/public/member/profile' &&
          req.method == 'GET') {
        return http.Response(rawPayload, 200);
      }
      if (req.url.path == '/api/v1/public/member/profile' &&
          req.method == 'PATCH') {
        capturedPatchBody = jsonDecode(req.body) as Map<String, dynamic>;
        final updated = jsonDecode(rawPayload) as Map<String, dynamic>;
        final attrs =
            (updated['data'] as Map<String, dynamic>)['attributes']
                as Map<String, dynamic>;
        for (final key in [
          'first_name',
          'last_name',
          'email',
          'phone',
          'address',
          'birth_date',
          'gender',
          'marital_status',
          'emergency_contact',
          'city',
          'occupation',
          'baptism_date',
        ]) {
          if (capturedPatchBody!.containsKey(key)) {
            attrs[key] = capturedPatchBody![key];
          }
        }
        return http.Response(jsonEncode(updated), 200);
      }
      return http.Response('{}', 404);
    });

    final repo = MemberSettingsRepositoryImpl(
      MemberSettingsRemoteDataSource(client),
    );

    final profile = await repo.getProfile(memberId: 9);
    expect(profile.id, 9);
    expect(profile.firstName, 'Juan José');
    expect(profile.lastName, 'Caicedo');
    expect(profile.fullName, 'Juan José Caicedo');
    expect(profile.documentType, 'national_id');
    expect(profile.documentNumber, '1112495038');
    expect(profile.birthDate, '1998-08-13');
    expect(profile.maritalStatus, 'single');
    expect(profile.emergencyContact, 'Karol Liceth Mina');
    expect(profile.emergencyContactPhone, isNull);
    expect(profile.emergencyContactRelationship, isNull);
    expect(profile.churchName, 'IUMEC Guachené');
    expect(profile.family, isNull);

    final updated = await repo.updateProfile(
      memberId: 9,
      changes: const MemberProfileChanges(
        firstName: 'Juan José',
        lastName: 'Caicedo Mina',
        address: 'Calle 9 a #3-22',
        city: 'Guachené, Cauca',
        birthDate: '1998-08-13',
        baptismDate: '2010-05-16',
        gender: 'male',
        maritalStatus: 'married',
        occupation: 'Docente',
        emergencyContact: 'Karol Liceth Mina',
        emergencyContactPhone: '3001112233',
        emergencyContactRelationship: 'spouse',
        churchId: 7,
      ),
    );

    expect(capturedPatchBody?['first_name'], 'Juan José');
    expect(capturedPatchBody?['last_name'], 'Caicedo Mina');
    expect(capturedPatchBody?['birth_date'], '1998-08-13');
    expect(capturedPatchBody?['gender'], 'male');
    expect(capturedPatchBody?['marital_status'], 'married');
    expect(capturedPatchBody?['city'], 'Guachené, Cauca');
    expect(capturedPatchBody?['occupation'], 'Docente');
    expect(capturedPatchBody?['baptism_date'], '2010-05-16');
    expect(capturedPatchBody?['church_id'], 7);
    // Email and phone only change with a confirmation code.
    expect(capturedPatchBody?.containsKey('email'), isFalse);
    expect(capturedPatchBody?.containsKey('phone'), isFalse);
    expect(capturedPatchBody?['emergency_contact'], {
      'name': 'Karol Liceth Mina',
      'phone': '3001112233',
      'relationship': 'spouse',
    });
    expect(updated.lastName, 'Caicedo Mina');
    expect(updated.gender, 'male');
    expect(updated.maritalStatus, 'married');
    expect(updated.emergencyContact, 'Karol Liceth Mina');
    expect(updated.emergencyContactPhone, '3001112233');
    expect(updated.emergencyContactRelationship, 'spouse');
    expect(updated.city, 'Guachené, Cauca');
    expect(updated.occupation, 'Docente');
    expect(updated.baptismDate, '2010-05-16');
  });

  test('contact change sends a code and confirms it', () async {
    final calls = <String, Map<String, dynamic>>{};
    final client = MockClient((req) async {
      calls[req.url.path] = jsonDecode(req.body) as Map<String, dynamic>;
      if (req.url.path.endsWith('/profile/contact/request-code')) {
        return http.Response(
          jsonEncode({
            'data': {'change_id': 'abc-123'},
          }),
          200,
        );
      }
      if (req.url.path.endsWith('/profile/contact/verify')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '9',
              'attributes': {
                'id': 9,
                'first_name': 'Juan',
                'last_name': 'Caicedo',
                'document_number': '1',
                'email': 'nuevo@example.com',
                'church': {'id': 4, 'name': 'IUMEC Guachené', 'city': 'Guachené'},
              },
            },
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'message': 'Ese ya es tu dato actual.'}), 422);
    });
    final repo = MemberSettingsRepositoryImpl(
      MemberSettingsRemoteDataSource(client),
    );

    final id = await repo.requestContactChange(
      field: MemberContactField.email,
      value: ' nuevo@example.com ',
    );
    expect(id, 'abc-123');
    expect(calls['/api/v1/public/member/profile/contact/request-code'],
        {'field': 'email', 'value': 'nuevo@example.com'});

    final profile = await repo.confirmContactChange(changeId: id, code: '123456');
    expect(calls['/api/v1/public/member/profile/contact/verify'],
        {'change_id': 'abc-123', 'code': '123456'});
    expect(profile.email, 'nuevo@example.com');
    expect(profile.churchId, 4);
    expect(profile.churchCity, 'Guachené');
  });

  testWidgets(
      'Mi perfil shows the member and church and saves edited personal data',
      (tester) async {
    Map<String, dynamic>? patchBody;
    final client = MockClient((req) async {
      if (req.url.path == '/api/v1/public/member/profile' &&
          req.method == 'PATCH') {
        patchBody = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'data': {
              'id': '9',
              'type': 'member_profiles',
              'attributes': {
                'id': 9,
                'first_name': patchBody!['first_name'],
                'last_name': patchBody!['last_name'],
                'full_name':
                    '${patchBody!['first_name']} ${patchBody!['last_name']}',
                'document_type': 'national_id',
                'document_number': '1112495038',
                'email': patchBody!['email'],
                'phone': patchBody!['phone'],
                'address': patchBody!['address'],
                'birth_date': patchBody!['birth_date'],
                'gender': patchBody!['gender'],
                'marital_status': patchBody!['marital_status'],
                'emergency_contact': patchBody!['emergency_contact'],
                'church': {'id': 4, 'name': 'IUMEC Guachené'},
                'preferences': {
                  'notify_push': true,
                  'notify_whatsapp': true,
                  'notify_email': true,
                  'show_birthday_in_community': true,
                  'preferred_language': 'es',
                },
                'family': null,
              },
            },
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final repo = MemberSettingsRepositoryImpl(
      MemberSettingsRemoteDataSource(client),
    );
    final provider = MemberSettingsProvider(
      GetMemberFullProfileUseCase(repo),
      UpdateMemberProfileUseCase(repo),
      UpdateMemberPreferencesUseCase(repo),
      AddFamilyMemberUseCase(repo),
      RemoveFamilyMemberUseCase(repo),
      RequestMemberContactChangeUseCase(repo),
      ConfirmMemberContactChangeUseCase(repo),
    );

    const initialProfile = MemberFullProfile(
      id: 9,
      firstName: 'Juan José',
      lastName: 'Caicedo',
      fullName: 'Juan José Caicedo',
      documentType: 'national_id',
      documentNumber: '1112495038',
      email: 'juan@example.com',
      phone: '3235121557',
      address: 'Calle 9 a #3-22',
      birthDate: '1998-08-13',
      gender: 'male',
      maritalStatus: 'single',
      emergencyContact: 'Karol Liceth Mina',
      churchName: 'IUMEC Guachené',
      preferences: MemberPreferences(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<MemberSettingsProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(
            body: MemberProfileBody(profile: initialProfile, wide: false),
          ),
        ),
      ),
    );

    expect(find.textContaining('1112495038'), findsOneWidget);
    expect(find.textContaining('IUMEC Guachené'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('profile_first_name')),
      'Juan Carlos',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('profile_save_btn')));
    await tester.tap(find.byKey(const ValueKey('profile_save_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(patchBody?['first_name'], 'Juan Carlos');
    // Email and phone change only with a code, never with the form.
    expect(patchBody?.containsKey('phone'), isFalse);
    expect(provider.profile?.firstName, 'Juan Carlos');
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
