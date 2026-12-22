import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// My Music (demo §3.8): the user adds audio files from their own device;
/// the library is theirs (names + paths persist on the device) and songs
/// play with a real audio player.
class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});
  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _Song {
  final String name;
  final String path;
  final int size;
  const _Song(this.name, this.path, this.size);
}

class _MusicScreenState extends State<MusicScreen> {
  final List<_Song> _songs = [];
  final Set<int> _selected = {};
  final AudioPlayer _player = AudioPlayer();
  int _current = -1;
  bool _playing = false;

  /// Add Music (v1.7.0 top button): adds a demo track row.
  void _addDemoTrack() {
    setState(() => _songs.add(_Song('Demo Track ${_songs.length + 1}', '', 0)));
    _save();
    showToast(context, 'Demo track added');
  }

  void _selectAll() {
    setState(() {
      if (_selected.length == _songs.length) {
        _selected.clear();
      } else {
        _selected.addAll(List.generate(_songs.length, (i) => i));
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
    _player.playerStateStream.listen((s) {
      if (mounted) setState(() => _playing = s.playing);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final raw = prefs.getStringList('my_music') ?? [];
    setState(() {
      _songs
        ..clear()
        ..addAll(raw.map((r) {
          final parts = r.split('|');
          return _Song(parts[0], parts.length > 1 ? parts[1] : '', parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0);
        }));
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('my_music', _songs.map((s) => '${s.name}|${s.path}|${s.size}').toList());
  }

  Future<void> _addMusic() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio, allowMultiple: true);
    if (result == null) return;
    setState(() {
      for (final f in result.files) {
        if (f.path != null) _songs.add(_Song(f.name, f.path!, f.size));
      }
    });
    await _save();
    if (mounted) showToast(context, '${result.files.length} song(s) added to My Music');
  }

  Future<void> _play(int i) async {
    if (_current == i) {
      if (_playing) {
        await _player.pause();
      } else {
        await _player.play();
      }
      return;
    }
    try {
      await _player.setFilePath(_songs[i].path);
      setState(() => _current = i);
      await _player.play();
    } catch (_) {
      if (mounted) showToast(context, 'Could not play this file — it may have been moved or deleted');
    }
  }

  String _sizeText(int bytes) {
    if (bytes <= 0) return '';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'My Music',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Row(children: [
          Icon(Icons.music_note, color: AppColors.purple, size: 22),
          SizedBox(width: 8),
          Expanded(child: Text('My Music — Apni Duniya Music Center', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
          // Hoby music effect (SVGA, staged).
          SvgaAnim(asset: AnimCatalog.svgaMusicEffect, size: 30, fallbackIcon: Icons.graphic_eq, fallbackColor: AppColors.purple),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: GoldButton(label: 'Add Music', icon: Icons.add, compact: true, onPressed: _addDemoTrack)),
          const SizedBox(width: 8),
          Expanded(child: GoldButton(label: _selected.length == _songs.length && _songs.isNotEmpty ? 'Deselect All' : 'Select All', icon: Icons.select_all, compact: true, onPressed: _selectAll)),
          const SizedBox(width: 8),
          Expanded(child: GoldButton(label: 'Upload', icon: Icons.upload, compact: true, onPressed: _addMusic)),
        ]),
        const SizedBox(height: 12),
        Card(child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.headphones, color: AppColors.pink, size: 20),
              SizedBox(width: 8),
              Text('Add Music', style: TextStyle(fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 6),
            const Text('Select audio files from your mobile or device and add them to your music library.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
            const SizedBox(height: 10),
            GoldButton(label: 'Add Music', icon: Icons.add, compact: true, onPressed: _addMusic),
          ]),
        )),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.library_music, color: AppColors.purple, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text('My Music — ${_songs.length} Songs', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
        ]),
        const SizedBox(height: 8),
        if (_songs.isEmpty)
          const Card(child: Padding(
            padding: EdgeInsets.all(22),
            child: Center(child: Text('No music added yet.', style: TextStyle(color: AppColors.textMuted))),
          ))
        else
          ..._songs.asMap().entries.map((en) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Row(mainAxisSize: MainAxisSize.min, children: [
                    Checkbox(
                      value: _selected.contains(en.key),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _selected.add(en.key);
                        } else {
                          _selected.remove(en.key);
                        }
                      }),
                    ),
                    IconButton(
                      icon: Icon(_current == en.key && _playing ? Icons.pause_circle : Icons.play_circle, color: AppColors.pink, size: 32),
                      onPressed: () => _play(en.key),
                    ),
                  ]),
                  title: Text(en.value.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                  subtitle: Text(_sizeText(en.value.size)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    onPressed: () async {
                      if (_current == en.key) {
                        await _player.stop();
                        _current = -1;
                      }
                      setState(() => _songs.removeAt(en.key));
                      await _save();
                    },
                  ),
                ),
              )),
        if (_current >= 0 && _current < _songs.length) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold.withValues(alpha: 0.6))),
            child: Row(children: [
              const Icon(Icons.music_note, color: AppColors.goldDark, size: 20),
              const SizedBox(width: 9),
              Expanded(child: Text('Now Playing: ${_songs[_current].name}', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700, fontSize: 13), overflow: TextOverflow.ellipsis)),
              IconButton(
                icon: Icon(_playing ? Icons.pause : Icons.play_arrow, color: AppColors.deepPurple),
                onPressed: () => _play(_current),
              ),
              IconButton(
                icon: const Icon(Icons.stop, color: AppColors.deepPurple),
                onPressed: () async {
                  await _player.stop();
                  setState(() => _current = -1);
                },
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}
