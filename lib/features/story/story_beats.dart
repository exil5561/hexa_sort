import '../gameplay/domain/level_definition.dart';

/// A short moment of the journey, shown once.
class StoryBeat {
  const StoryBeat(this.id, this.lines, {this.gloom = false});

  final String id;

  /// Localization keys, one speech bubble each.
  final List<String> lines;

  /// Whether the Gloom appears next to Pip.
  final bool gloom;
}

abstract final class StoryBeats {
  static const _wake = StoryBeat('wake', ['storyWake', 'storyHelp']);
  static const _stone = StoryBeat('stone', ['tipStone']);
  static const _gloom = StoryBeat('gloom', [
    'storyGloom',
    'tipGloom',
  ], gloom: true);
  static const _boss = StoryBeat('boss', ['tipBoss'], gloom: true);

  static const _chapterStarts = {
    26: StoryBeat('meadow', ['storyMeadow']),
    51: StoryBeat('lake', ['storyLake']),
    76: StoryBeat('forest', ['storyForest'], gloom: true),
  };
  static const _chapterEnds = {
    25: StoryBeat('win1', ['storyWin1']),
    50: StoryBeat('win2', ['storyWin2']),
    75: StoryBeat('win3', ['storyWin3']),
    100: StoryBeat('win4', ['storyWin4', 'storyEnd']),
  };

  /// Beats before [level]. At most two, so an existing player who updates in
  /// the middle of the journey is not held up by every missed lesson at once.
  static List<StoryBeat> before(LevelDefinition level, Set<String> seen) => [
    _wake,
    ?_chapterStarts[level.number],
    if (level.isBoss) _boss,
    if (level.gloomInterval != null && !level.isBoss) _gloom,
    if (level.blockedCells.isNotEmpty) _stone,
  ].where((beat) => !seen.contains(beat.id)).take(2).toList();

  static List<StoryBeat> after(int level, Set<String> seen) =>
      [?_chapterEnds[level]].where((beat) => !seen.contains(beat.id)).toList();
}
