import 'package:injectable/injectable.dart';
import '../../domain/entities/metronome_settings.dart';
import '../../domain/repositories/metronome_repository.dart';
import '../sources/local/metronome_local_data_source.dart';

@LazySingleton(as: MetronomeRepository)
class MetronomeRepositoryImpl implements MetronomeRepository {
  final MetronomeLocalDataSource _local;
  const MetronomeRepositoryImpl(this._local);

  @override
  Future<MetronomeSettings> getSettings() => _local.read();

  @override
  Future<void> saveSettings(MetronomeSettings settings) => _local.save(settings);
}
