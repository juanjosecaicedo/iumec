import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/domain/entities/worship_reminder_rule.dart';
import 'package:iumec/domain/entities/worship_template.dart';
import 'fake_worship_templates_repository.dart';

void main() {
  late FakeWorshipTemplatesRepository repo;
  setUp(() => repo = FakeWorshipTemplatesRepository());

  test('templates load, fail quietly and refresh', () async {
    final p = templatesProvider(repo);
    await p.load();
    expect(p.templates.length, 2);
    expect(p.loaded, isTrue);
    repo.failure = const NetworkFailure();
    await p.load();
    expect(p.error, isNotNull);
    expect(p.loaded, isFalse);
  });

  test('using a template returns what happened', () async {
    final p = templatesProvider(repo);
    final result = await p.createPlan(sundayTemplate, sundaySource);
    expect(repo.usedTemplate, 1);
    expect(result!.planId, 9);
    expect(result.skipped.single.fullName, 'Ana');
    expect((await p.pendingSources())!.single.title, 'Culto de domingo');
  });

  test('deleting removes the template, a failure keeps it', () async {
    final p = templatesProvider(repo);
    await p.load();
    repo.saveFailure = const ForbiddenFailure('Sin permiso');
    expect(await p.remove(sundayTemplate), isFalse);
    expect(p.templates.length, 2);
    expect(p.actionError, 'Sin permiso');
    repo.saveFailure = null;
    expect(await p.remove(sundayTemplate), isTrue);
    expect(p.templates.single.name, 'Vigilia');
  });

  test('form reorders moments and sends them in the new order', () async {
    final p = formProvider(repo)..start(sundayTemplate);
    p.reorderMoment(0, 1);
    expect(p.moments.map((m) => m.title), ['Mensaje', 'Oración']);
    p.addSlot(
      const WorshipTemplateSlot(positionId: 3, positionName: 'Teclado'),
    );
    p.removeSlot(0);
    final saved = await p.save(name: ' Nueva ', planTitle: '', notes: 'n');
    expect(saved, isNotNull);
    expect(repo.saved!.id, 1);
    expect(repo.saved!.name, 'Nueva');
    expect(repo.saved!.planTitle, isNull);
    expect(repo.saved!.moments.first.title, 'Mensaje');
    expect(repo.saved!.slots.single.positionName, 'Teclado');
  });

  test('form shows the 422 of the name and blocks an empty name', () async {
    final p = formProvider(repo)..start(null);
    expect(await p.save(name: ' '), isNull);
    expect(p.nameError, isNotNull);
    repo.saveFailure = const ValidationFailure(
      'x',
      fieldErrors: {
        'name': ['Ya existe una plantilla con ese nombre.'],
      },
    );
    expect(await p.save(name: 'Culto'), isNull);
    expect(p.nameError, 'Ya existe una plantilla con ese nombre.');
    expect(p.saving, isFalse);
  });

  test('rules load with template names and save, update and delete', () async {
    final p = rulesProvider(repo);
    await p.load();
    expect(p.rules.length, 1);
    expect(p.templateName(1), 'Culto dominical');
    expect(p.templateName(null), isNull);
    const rule = WorshipReminderRule(
      id: 0,
      templateId: 2,
      daysBefore: 1,
      hour: 7,
      minute: 30,
      audience: WorshipReminderAudience.everyone,
    );
    expect(await p.save(rule), isTrue);
    expect(p.rules.length, 2);
    expect(repo.savedRule!.apiTime, '07:30');
    await p.remove(p.rules.first);
    expect(p.rules.single.id, 7);
  });

  test('a duplicated rule keeps the message of the API', () async {
    final p = rulesProvider(repo);
    repo.saveFailure = const ValidationFailure(
      'x',
      fieldErrors: {
        'days_before': ['Ya existe una regla igual.'],
      },
    );
    const rule = WorshipReminderRule(
      id: 0,
      daysBefore: 1,
      hour: 7,
      minute: 0,
      audience: WorshipReminderAudience.pending,
    );
    expect(await p.save(rule), isFalse);
    expect(p.actionError, 'Ya existe una regla igual.');
  });
}
