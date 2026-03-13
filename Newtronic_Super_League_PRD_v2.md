# NEWTRONIC SUPER LEAGUE — Technical PRD v2.0
**Flutter / Dart · Offline-First · Local SQLite Persistence · Android 11+**
Version 2.0 · February 2026 · Optimised for AI Implementation Generation

> UI/UX rules and design tokens are intentionally excluded — see companion UI Guide Rules document.
> This PRD covers only data models, algorithms, state architecture, persistence, and business logic.

---

## 1. TECH STACK & PACKAGE MANIFEST

Flutter 3.x (Dart 3.x). **Minimum SDK: Android 30 (Android 11) / iOS 14.** Target SDK: Android 34. No backend. No network calls. Zero server dependency. All persistence is local SQLite via sqflite.

| Package | Version | Purpose |
|---|---|---|
| flutter_riverpod | ^2.5 | Global state — providers & notifiers |
| riverpod_annotation | ^2.3 | Code-gen annotations for providers |
| sqflite | ^2.3 | SQLite local DB — all persistence |
| path_provider | ^2.1 | Locate app documents directory |
| path | ^1.9 | Path string manipulation |
| uuid | ^4.3 | UUID v4 for all entity IDs |
| freezed | ^2.4 | Immutable data classes + union types |
| freezed_annotation | ^2.4 | Freezed annotations |
| json_serializable | ^6.7 | JSON encode/decode for backup export |
| build_runner | ^2.4 | Code generation runner |
| go_router | ^13.x | Declarative navigation |
| image_picker | ^1.1 | Pick team photo from gallery or camera |
| image_cropper | ^7.x | Optional square-crop before saving photo |
| share_plus | ^7.x | Export tournament JSON via OS share sheet |
| intl | ^0.19 | Date/number formatting |

### 1.1 Android Manifest Permissions Required

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<!-- READ_MEDIA_IMAGES replaces READ_EXTERNAL_STORAGE on Android 13+ (API 33+) -->
<!-- For Android 11 (API 30) and 12 (API 31-32): -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.CAMERA" />

<!-- android/app/build.gradle -->
android {
    defaultConfig {
        minSdkVersion 30          // Android 11
        targetSdkVersion 34
        compileSdkVersion 34
    }
}
```

### 1.2 iOS Info.plist Keys Required

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Digunakan untuk memilih foto peserta kompetisi.</string>
<key>NSCameraUsageDescription</key>
<string>Digunakan untuk mengambil foto peserta kompetisi.</string>
```

---

## 2. DATA ARCHITECTURE (LOCAL SQLITE)

Single DB file: **nsl_data.db** stored in `getApplicationDocumentsDirectory()`. `PRAGMA foreign_keys = ON` enforced on every connection open. All child rows cascade-delete with parent. Standings is a materialised table — fully recomputed from scratch after every score update.

### 2.1 Complete SQLite DDL

```sql
-- TOURNAMENTS
CREATE TABLE tournaments (
  id           TEXT PRIMARY KEY,            -- UUID v4
  name         TEXT NOT NULL,
  type         TEXT NOT NULL,               -- 'LEAGUE' | 'CUP'
  home_away    INTEGER NOT NULL DEFAULT 0,  -- 0=single leg, 1=home+away legs
  status       TEXT NOT NULL DEFAULT 'SETUP', -- SETUP | ACTIVE | FINISHED
  win_pts      INTEGER NOT NULL DEFAULT 3,
  draw_pts     INTEGER NOT NULL DEFAULT 1,
  loss_pts     INTEGER NOT NULL DEFAULT 0,
  created_at   TEXT NOT NULL,               -- ISO-8601
  updated_at   TEXT NOT NULL                -- ISO-8601
);

-- TEAMS
CREATE TABLE teams (
  id             TEXT PRIMARY KEY,          -- UUID v4
  tournament_id  TEXT NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  name           TEXT NOT NULL,
  photo_path     TEXT,                      -- NULLABLE — local absolute file path
                                            -- stored as: appDocDir/team_photos/{uuid}.jpg
                                            -- NULL when player has no photo
  seed           INTEGER                    -- cup seeding order; NULL for league
);

-- ROUNDS
CREATE TABLE rounds (
  id             TEXT PRIMARY KEY,
  tournament_id  TEXT NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  round_number   INTEGER NOT NULL,
  label          TEXT NOT NULL,             -- 'Matchday 1' | 'Quarter Final' | etc.
  leg            INTEGER NOT NULL DEFAULT 1, -- 1=first leg, 2=second leg
  is_completed   INTEGER NOT NULL DEFAULT 0
);

-- MATCHES
CREATE TABLE matches (
  id                 TEXT PRIMARY KEY,
  tournament_id      TEXT NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  round_id           TEXT NOT NULL REFERENCES rounds(id) ON DELETE CASCADE,
  home_team_id       TEXT NOT NULL REFERENCES teams(id),
  away_team_id       TEXT NOT NULL REFERENCES teams(id),
  home_score         INTEGER,               -- NULL = not played yet
  away_score         INTEGER,               -- NULL = not played yet
  leg                INTEGER NOT NULL DEFAULT 1,
  first_leg_match_id TEXT,                  -- FK to first-leg match (for aggregate)
  status             TEXT NOT NULL DEFAULT 'PENDING', -- PENDING | PLAYED
  played_at          TEXT,                  -- ISO-8601, nullable
  forced_winner_id   TEXT                   -- nullable; set when AggregateDrawException resolved manually
);

-- STANDINGS (materialised — recomputed after every score update)
CREATE TABLE standings (
  id              TEXT PRIMARY KEY,         -- '{tournament_id}-{team_id}'
  tournament_id   TEXT NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  team_id         TEXT NOT NULL REFERENCES teams(id),
  played          INTEGER NOT NULL DEFAULT 0,
  won             INTEGER NOT NULL DEFAULT 0,
  drawn           INTEGER NOT NULL DEFAULT 0,
  lost            INTEGER NOT NULL DEFAULT 0,
  goals_for       INTEGER NOT NULL DEFAULT 0,
  goals_against   INTEGER NOT NULL DEFAULT 0,
  goal_diff       INTEGER NOT NULL DEFAULT 0,
  points          INTEGER NOT NULL DEFAULT 0,
  UNIQUE(tournament_id, team_id)
);

-- INDEXES
CREATE INDEX idx_teams_tournament    ON teams(tournament_id);
CREATE INDEX idx_rounds_tournament   ON rounds(tournament_id);
CREATE INDEX idx_matches_tournament  ON matches(tournament_id);
CREATE INDEX idx_matches_round       ON matches(round_id);
CREATE INDEX idx_standings_pts       ON standings(tournament_id, points DESC);
```

### 2.2 Photo Storage Convention

Team photos are stored as **files** in the app documents directory, **not** as BLOBs in SQLite. The `photo_path` column stores the absolute local path string. This keeps the DB small and allows efficient `Image.file()` rendering.

```dart
// Photo file naming convention
final photoDir = Directory(
  join((await getApplicationDocumentsDirectory()).path, 'team_photos')
);
await photoDir.create(recursive: true);

// On save: generate UUID filename, copy picked file
final destPath = join(photoDir.path, '${const Uuid().v4()}.jpg');
await pickedFile.saveTo(destPath);   // XFile.saveTo()

// On team delete: delete file if photo_path != null
if (team.photoPath != null) {
  final file = File(team.photoPath!);
  if (await file.exists()) await file.delete();
}

// Standings query — joins teams to get photo_path alongside standing data
SELECT s.*, t.name AS team_name, t.photo_path
FROM standings s
JOIN teams t ON t.id = s.team_id
WHERE s.tournament_id = ?
ORDER BY s.points DESC, s.goal_diff DESC, s.goals_for DESC, t.name ASC;
```

---

## 3. DART DATA MODELS (Freezed)

All models use `@freezed`. Manual `toMap()`/`fromMap()` helpers for sqflite. `json_serializable` for backup export. `photo_path` is always nullable — never required.

```dart
// lib/features/tournament/domain/tournament.dart
@freezed
class Tournament with _$Tournament {
  const factory Tournament({
    required String id,
    required String name,
    required TournamentType type,       // enum: league | cup
    required bool homeAway,
    required TournamentStatus status,   // enum: setup | active | finished
    required int winPoints,
    required int drawPoints,
    required int lossPoints,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Tournament;
  factory Tournament.fromJson(Map<String,dynamic> j) => _$TournamentFromJson(j);
}

// lib/features/team/domain/team.dart
@freezed
class Team with _$Team {
  const factory Team({
    required String id,
    required String tournamentId,
    required String name,
    String? photoPath,    // NULLABLE — absolute local file path; null = no photo
    int? seed,            // cup seeding; null for league
  }) = _Team;
  factory Team.fromJson(Map<String,dynamic> j) => _$TeamFromJson(j);
}

extension TeamX on Team {
  bool get hasPhoto => photoPath != null;
  File? get photoFile => photoPath != null ? File(photoPath!) : null;
}

// lib/features/fixture/domain/round.dart
@freezed
class Round with _$Round {
  const factory Round({
    required String id,
    required String tournamentId,
    required int roundNumber,
    required String label,
    required int leg,
    required bool isCompleted,
  }) = _Round;
}

// lib/features/fixture/domain/match.dart
@freezed
class Match with _$Match {
  const factory Match({
    required String id,
    required String tournamentId,
    required String roundId,
    required String homeTeamId,
    required String awayTeamId,
    int? homeScore,
    int? awayScore,
    required int leg,
    String? firstLegMatchId,
    String? forcedWinnerId,   // set when aggregate draw resolved manually
    required MatchStatus status,
    DateTime? playedAt,
  }) = _Match;
}

// lib/features/standings/domain/standing.dart
@freezed
class Standing with _$Standing {
  const factory Standing({
    required String id,
    required String tournamentId,
    required String teamId,
    required String teamName,       // denormalised from JOIN query
    String? teamPhotoPath,          // NULLABLE — denormalised from JOIN query
    required int played,
    required int won,
    required int drawn,
    required int lost,
    required int goalsFor,
    required int goalsAgainst,
    required int goalDiff,
    required int points,
  }) = _Standing;
}

// Enums
enum TournamentType   { league, cup }
enum TournamentStatus { setup, active, finished }
enum MatchStatus      { pending, played }
```

---

## 4. FIXTURE GENERATION ALGORITHMS

### 4.1 League — Round-Robin (Circle Method + Fisher-Yates Shuffle)

```dart
/// homeAway=false: N-1 rounds total
/// homeAway=true : 2*(N-1) rounds total (second leg swaps home/away)
/// Odd team count: pad with 'BYE' sentinel — BYE pairs NOT inserted into DB
List<List<(String, String)>> generateLeagueFixtures({
  required List<String> teamIds,
  required bool homeAway,
}) {
  final teams = List<String>.from(teamIds)..shuffle(Random.secure());
  if (teams.length % 2 != 0) teams.add('BYE');
  final n = teams.length;
  final rounds = <List<(String, String)>>[];

  for (int r = 0; r < n - 1; r++) {
    final round = <(String, String)>[];
    for (int i = 0; i < n ~/ 2; i++) {
      final home = teams[i];
      final away = teams[n - 1 - i];
      if (home != 'BYE' && away != 'BYE') round.add((home, away));
    }
    rounds.add(round);
    // Rotate: fix teams[0], rotate teams[1..]
    teams.insert(1, teams.removeLast());
  }

  if (homeAway) {
    final leg2 = rounds.map((r) => r.map((m) => (m.$2, m.$1)).toList()).toList();
    return [...rounds, ...leg2];
  }
  return rounds;
}
```

### 4.2 Cup — Single Elimination (Seed Pairing + Power-of-2 Padding)

```dart
/// Seeds: 1 vs N, 2 vs N-1, ...
/// Pad to next power of 2 with BYE. BYE opponents auto-advance — no match record inserted.
List<(String, String)> generateCupRound1({
  required List<String> seededTeams,  // ordered by seed asc
}) {
  final n = _nextPow2(seededTeams.length);
  final padded = [...seededTeams, ...List.filled(n - seededTeams.length, 'BYE')];
  return [
    for (int i = 0; i < n ~/ 2; i++) (padded[i], padded[n - 1 - i])
  ];
}

/// Called after all matches in a round are PLAYED to generate next round.
List<(String, String)> advanceCupRound(List<Match> completedRound) {
  final winners = completedRound.map(_pickWinner).toList();
  return [for (int i = 0; i < winners.length; i += 2) (winners[i], winners[i+1])];
}

String _pickWinner(Match m) =>
    m.homeScore! > m.awayScore! ? m.homeTeamId : m.awayTeamId;
    // Draws in single-leg cup: away team advances (configurable flag)

String cupRoundLabel(int totalTeams, int roundIndex) {
  final remaining = totalTeams ~/ pow(2, roundIndex);
  return switch (remaining) {
    2  => 'Final',
    4  => 'Semi Final',
    8  => 'Quarter Final',
    16 => 'Round of 16',
    32 => 'Round of 32',
    _  => 'Round ${roundIndex + 1}',
  };
}

int _nextPow2(int n) { int p = 1; while (p < n) p <<= 1; return p; }
```

### 4.3 Aggregate Score Resolution (Home & Away Cup)

```dart
/// Called when 2nd-leg score is submitted.
/// Throws AggregateDrawException if still level — UI prompts manual winner selection.
String resolveAggregate({
  required Match leg1,
  required Match leg2,          // home/away roles swapped vs leg1
  required bool awayGoalsRule,
}) {
  final aggA = leg1.homeScore! + leg2.awayScore!;  // team A cumulative
  final aggB = leg1.awayScore! + leg2.homeScore!;  // team B cumulative

  if (aggA > aggB) return leg1.homeTeamId;
  if (aggB > aggA) return leg1.awayTeamId;

  if (awayGoalsRule) {
    final awayA = leg2.awayScore!;  // team A goals scored away
    final awayB = leg1.awayScore!;  // team B goals scored away
    if (awayA > awayB) return leg1.homeTeamId;
    if (awayB > awayA) return leg1.awayTeamId;
  }
  // Total tie: force manual resolution
  throw AggregateDrawException(leg1Id: leg1.id, leg2Id: leg2.id);
  // Resolution stored in matches.forced_winner_id
}
```

---

## 5. STANDINGS COMPUTATION

Full recompute from scratch on every score update. Uses a single DB batch. Tiebreaker applied in Dart after fetch. Standings JOIN teams table to retrieve `team_name` and `photo_path`.

```dart
Future<void> recomputeStandings(String tournamentId, Database db) async {
  // 1. Fetch points config
  final cfg = (await db.query('tournaments',
      where: 'id=?', whereArgs: [tournamentId])).first;
  final winPts  = cfg['win_pts']  as int;
  final drawPts = cfg['draw_pts'] as int;
  final lossPts = cfg['loss_pts'] as int;

  // 2. Fetch all played matches
  final matches = await db.query('matches',
      where: 'tournament_id=? AND status=?',
      whereArgs: [tournamentId, 'played']);

  // 3. Accumulate per-team stats
  final acc = <String, _Acc>{};
  for (final m in matches) {
    final h   = m['home_team_id'] as String;
    final a   = m['away_team_id'] as String;
    final hs  = m['home_score']   as int;
    final as_ = m['away_score']   as int;
    acc.putIfAbsent(h, _Acc.new);
    acc.putIfAbsent(a, _Acc.new);
    acc[h]!.played++;  acc[a]!.played++;
    acc[h]!.gf += hs;  acc[h]!.ga += as_;
    acc[a]!.gf += as_; acc[a]!.ga += hs;
    if (hs > as_)       { acc[h]!.w++; acc[a]!.l++; }
    else if (as_ > hs)  { acc[h]!.l++; acc[a]!.w++; }
    else                { acc[h]!.d++; acc[a]!.d++; }
  }

  // 4. Batch upsert (photo_path not stored here — retrieved via JOIN at read time)
  final batch = db.batch();
  acc.forEach((teamId, s) {
    final pts = s.w * winPts + s.d * drawPts + s.l * lossPts;
    batch.insert('standings', {
      'id':            '$tournamentId-$teamId',
      'tournament_id': tournamentId,
      'team_id':       teamId,
      'played':        s.played,
      'won':           s.w,
      'drawn':         s.d,
      'lost':          s.l,
      'goals_for':     s.gf,
      'goals_against': s.ga,
      'goal_diff':     s.gf - s.ga,
      'points':        pts,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  });
  await batch.commit(noResult: true);
}

// Standings read query (StandingsRepository.getStandings):
const _standingsQuery = '''
  SELECT
    s.id, s.tournament_id, s.team_id,
    t.name        AS team_name,
    t.photo_path,                  -- nullable; null = render placeholder avatar
    s.played, s.won, s.drawn, s.lost,
    s.goals_for, s.goals_against, s.goal_diff, s.points
  FROM standings s
  JOIN teams t ON t.id = s.team_id
  WHERE s.tournament_id = ?
  ORDER BY s.points DESC, s.goal_diff DESC, s.goals_for DESC, t.name ASC
''';

// Tiebreaker sort order (applied in Dart after fetch):
// 1. points DESC  2. goal_diff DESC  3. goals_for DESC  4. team_name ASC

class _Acc { int played=0, w=0, d=0, l=0, gf=0, ga=0; }
```

---

## 6. TEAM PHOTO MANAGEMENT

Photo is optional at all times — never required. Picked via `image_picker` (gallery or camera). Stored as a compressed JPEG in app documents directory. `photo_path` stored in teams table. File deleted from filesystem when team is deleted or photo is removed.

### 6.1 Photo Lifecycle & Repository Logic

```dart
class TeamPhotoService {
  static const _dir       = 'team_photos';
  static const _dimension = 512;   // resize square target (px)

  /// Pick from gallery or camera, compress, save to appDocDir/team_photos/, return absolute path.
  Future<String?> pickAndSave(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source:       source,
      maxWidth:     _dimension.toDouble(),
      maxHeight:    _dimension.toDouble(),
      imageQuality: 80,                    // JPEG quality 0-100
    );
    if (picked == null) return null;       // user cancelled

    final dir = Directory(
        join((await getApplicationDocumentsDirectory()).path, _dir));
    await dir.create(recursive: true);

    final dest = join(dir.path, '${const Uuid().v4()}.jpg');
    await picked.saveTo(dest);
    return dest;
  }

  /// Delete file at path if it exists. Safe to call with null.
  Future<void> deleteIfExists(String? path) async {
    if (path == null) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  /// Bulk cleanup — called on tournament delete.
  Future<void> deleteAllForTournament(List<Team> teams) async {
    for (final t in teams) await deleteIfExists(t.photoPath);
  }
}
```

### 6.2 Team Photo Update Flow (Repository Layer)

```dart
// TeamRepository.upsertTeam — handles photo replacement atomically
Future<void> upsertTeam(Team team, {String? newPhotoPath, bool removePhoto = false}) async {
  final db = await _db;
  String? finalPhotoPath = team.photoPath;

  if (removePhoto) {
    await _photoService.deleteIfExists(team.photoPath);
    finalPhotoPath = null;
  } else if (newPhotoPath != null && newPhotoPath != team.photoPath) {
    await _photoService.deleteIfExists(team.photoPath);  // delete old file first
    finalPhotoPath = newPhotoPath;
  }

  await db.insert('teams', {
    'id':            team.id,
    'tournament_id': team.tournamentId,
    'name':          team.name,
    'photo_path':    finalPhotoPath,     // null is valid — SQLite allows NULL TEXT
    'seed':          team.seed,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
```

### 6.3 Photo Constraints & Validation

| Constraint | Value | Enforcement |
|---|---|---|
| Required | NO — fully optional | Never block team save if null |
| Max dimensions | 512 x 512 px | image_picker maxWidth/maxHeight params |
| JPEG quality | 80% | image_picker imageQuality param |
| Approx max size | ~500 KB per file | Enforced via quality + resize combo |
| Storage location | appDocDir/team_photos/{uuid}.jpg | TeamPhotoService.pickAndSave() |
| On team delete | File deleted from filesystem | TeamRepository.delete() calls photoService.deleteIfExists() |
| On photo replace | Old file deleted, new file saved | TeamRepository.upsertTeam() handles atomically |
| On tournament delete | All team photo files deleted | TeamRepository.deleteAllForTournament() |
| Null display | Show default avatar placeholder | Standings widget checks teamPhotoPath == null |

---

## 7. RIVERPOD STATE ARCHITECTURE

Pattern: Screen → Provider → Repository → DAO (sqflite). All providers are `AsyncNotifierProvider` or `NotifierProvider`. Invalidate downstream providers after mutations.

| Provider | Type | Exposes |
|---|---|---|
| tournamentListProvider | AsyncNotifier\<List\<Tournament\>\> | All tournaments, ordered by updated_at DESC |
| activeTournamentProvider | StateProvider\<String?\> | Currently selected tournament ID |
| teamsProvider(tourId) | AsyncNotifier\<List\<Team\>\> | Teams sorted by seed (cup) or name (league) |
| roundsProvider(tourId) | AsyncNotifier\<List\<Round\>\> | All rounds ordered by round_number ASC |
| matchesProvider(roundId) | AsyncNotifier\<List\<Match\>\> | Matches in a round |
| standingsProvider(tourId) | AsyncNotifier\<List\<Standing\>\> | Sorted standings incl. teamName & teamPhotoPath |
| bracketProvider(tourId) | AsyncNotifier\<BracketTree\> | Nested structure for bracket screen rendering |
| teamPhotoServiceProvider | Provider\<TeamPhotoService\> | Singleton photo file service |

### 7.1 Repository Interface Contracts

```dart
abstract class ITournamentRepository {
  Future<List<Tournament>> getAll();
  Future<Tournament?> getById(String id);
  Future<void> create(Tournament t);
  Future<void> update(Tournament t);
  Future<void> delete(String id);        // cascades + cleans all team photos
}

abstract class ITeamRepository {
  Future<List<Team>> getByTournament(String tourId);
  Future<void> upsertTeam(Team t, {String? newPhotoPath, bool removePhoto});
  Future<void> delete(String teamId);    // cleans photo file
  Future<void> reorderSeeds(String tourId, List<String> orderedIds);
}

abstract class IMatchRepository {
  Future<List<Match>> getByRound(String roundId);
  Future<Match?> getById(String id);
  Future<void> upsertMatch(Match m);
  Future<void> updateScore(String matchId, int home, int away);
}

abstract class IStandingsRepository {
  Future<List<Standing>> get(String tourId);  // uses JOIN query with photo_path
  Future<void> recompute(String tourId);
}
```

---

## 8. SCREEN MAP & go_router ROUTES

| Route | Screen | Params | Data Needed |
|---|---|---|---|
| / | HomeScreen | — | tournamentListProvider |
| /new | CreateTournamentScreen | — | — |
| /t/:id | TournamentDashboard | id | activeTournamentProvider |
| /t/:id/setup | TeamSetupScreen | id | teamsProvider(id) |
| /t/:id/round/:rid | RoundScreen | id, rid | matchesProvider(rid), teamsProvider(id) |
| /t/:id/standings | StandingsScreen | id | standingsProvider(id) — includes photo_path |
| /t/:id/bracket | BracketScreen | id | bracketProvider(id) |
| /match/:mid | MatchDetailScreen | mid | match, both teams, firstLegMatch if leg==2 |

```dart
final router = GoRouter(initialLocation: '/', routes: [
  GoRoute(path: '/', builder: (_,__) => const HomeScreen()),
  GoRoute(path: '/new', builder: (_,__) => const CreateTournamentScreen()),
  GoRoute(
    path: '/t/:id',
    builder: (_,s) => TournamentDashboard(id: s.pathParameters['id']!),
    routes: [
      GoRoute(path: 'setup',
          builder: (_,s) => TeamSetupScreen(id: s.pathParameters['id']!)),
      GoRoute(path: 'standings',
          builder: (_,s) => StandingsScreen(id: s.pathParameters['id']!)),
      GoRoute(path: 'bracket',
          builder: (_,s) => BracketScreen(id: s.pathParameters['id']!)),
      GoRoute(path: 'round/:rid',
          builder: (_,s) => RoundScreen(
            tourId:  s.pathParameters['id']!,
            roundId: s.pathParameters['rid']!)),
    ],
  ),
  GoRoute(path: '/match/:mid',
      builder: (_,s) => MatchDetailScreen(id: s.pathParameters['mid']!)),
]);
```

---

## 9. FEATURE FLOW SPECS

### 9.1 Tournament Creation

| Step | Input | Validation | DB Side Effect |
|---|---|---|---|
| 1 | Tournament name | minLen=3, maxLen=40 | — |
| 2 | Type: LEAGUE / CUP | required | — |
| 3 | Home & Away toggle | optional | Visible for both types |
| 4 | Win/Draw/Loss points | Int >= 0; win > draw >= loss | Default 3/1/0 |
| 5 | Tap CREATE | all fields valid | INSERT tournaments (status=SETUP); push /t/:id/setup |

### 9.2 Team Registration with Photo

| Step | Action | Required | Notes |
|---|---|---|---|
| 1 | Enter team/player name | YES | minLen=2, maxLen=30, unique within tournament |
| 2 | Tap photo area / icon | NO | Shows bottom sheet: Gallery \| Camera \| Skip |
| 3 | Pick or capture image | NO | image_picker returns XFile |
| 4 | Auto-resize & compress | NO | 512x512px, JPEG q=80 — handled in TeamPhotoService |
| 5 | Confirm / Save team | YES | INSERT teams; photo_path = null if skipped |
| 6 | Edit team (post-creation) | — | Can add/change/remove photo at any time pre-ACTIVE |

### 9.3 Fixture Generation Trigger

```dart
// Precondition: status == SETUP && teams.length >= 2
Future<void> generateAndPersist(String tourId) async {
  final tourney = await _tourRepo.getById(tourId);
  final teams   = await _teamRepo.getByTournament(tourId);

  final roundPairs = tourney.type == TournamentType.league
      ? generateLeagueFixtures(
          teamIds:  teams.map((t) => t.id).toList(),
          homeAway: tourney.homeAway)
      : [generateCupRound1(
          seededTeams: teams.map((t) => t.id).toList())];

  final db = await _db;
  final batch = db.batch();

  for (int r = 0; r < roundPairs.length; r++) {
    final rid = const Uuid().v4();
    batch.insert('rounds', {
      'id': rid, 'tournament_id': tourId,
      'round_number': r + 1,
      'label': tourney.type == TournamentType.league
          ? 'Matchday ${r + 1}'
          : cupRoundLabel(teams.length, r),
      'leg': tourney.homeAway && r >= roundPairs.length ~/ 2 ? 2 : 1,
      'is_completed': 0,
    });
    for (final pair in roundPairs[r]) {
      if (pair.$1 == 'BYE' || pair.$2 == 'BYE') continue;
      batch.insert('matches', {
        'id': const Uuid().v4(),
        'tournament_id': tourId, 'round_id': rid,
        'home_team_id': pair.$1, 'away_team_id': pair.$2,
        'leg': 1, 'status': 'PENDING',
      });
    }
  }
  batch.update('tournaments',
      {'status': 'ACTIVE', 'updated_at': DateTime.now().toIso8601String()},
      where: 'id=?', whereArgs: [tourId]);
  await batch.commit(noResult: true);
}
```

### 9.4 Score Entry Post-Save Pipeline

```dart
Future<void> submitScore(String matchId, int home, int away, WidgetRef ref) async {
  await _matchRepo.updateScore(matchId, home, away);
  final match   = await _matchRepo.getById(matchId);
  final tourney = await _tourRepo.getById(match!.tournamentId);

  if (tourney.type == TournamentType.league) {
    await _standingsRepo.recompute(tourney.id);
    ref.invalidate(standingsProvider(tourney.id));
  } else {
    await _checkCupRoundCompletion(match, tourney);
  }
  ref.invalidate(matchesProvider(match.roundId));
}

Future<void> _checkCupRoundCompletion(Match m, Tournament t) async {
  final all = await _matchRepo.getByRound(m.roundId);
  if (!all.every((x) => x.status == MatchStatus.played)) return;

  if (t.homeAway && m.leg == 1) { _generateSecondLeg(all, t); return; }

  final winners = t.homeAway
      ? all.where((x) => x.leg == 2).map((l2) {
          final l1 = all.firstWhere((x) => x.id == l2.firstLegMatchId!);
          return resolveAggregate(leg1: l1, leg2: l2, awayGoalsRule: false);
        }).toList()
      : all.map(_pickWinner).toList();

  if (winners.length == 1) {
    await _tourRepo.update(t.copyWith(status: TournamentStatus.finished));
    return;
  }
  final nextPairs = [for (int i=0; i<winners.length; i+=2) (winners[i], winners[i+1])];
  await _persistCupRound(t, nextPairs);
}
```

---

## 10. LOCAL STORAGE & PERSISTENCE STRATEGY

| Data Type | Storage | Location | Notes |
|---|---|---|---|
| Tournaments / Rounds / Matches / Standings | SQLite | nsl_data.db | Single file; cascade deletes; batch commits |
| Teams | SQLite | nsl_data.db — teams table | photo_path col is nullable TEXT |
| Team photos | File system | appDocDir/team_photos/{uuid}.jpg | Managed by TeamPhotoService; deleted on team/tournament delete |
| App preferences | SharedPreferences | OS-managed | Theme, language — separate from sqflite |
| Tournament backup | JSON export file | User-chosen via share_plus | Full snapshot incl. photo_path strings; photo files NOT embedded |

### 10.1 Database Init & Migration

```dart
class DatabaseHelper {
  static const _name    = 'nsl_data.db';
  static const _version = 1;
  static Database? _db;

  Future<Database> get database async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), _name),
      version:     _version,
      onCreate:    _onCreate,
      onUpgrade:   _onUpgrade,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(ddlTournaments);
    await db.execute(ddlTeams);
    await db.execute(ddlRounds);
    await db.execute(ddlMatches);
    await db.execute(ddlStandings);
    await db.execute(ddlIndexes);
    // Ensure team_photos directory exists on first launch
    final dir = Directory(join(
        (await getApplicationDocumentsDirectory()).path, 'team_photos'));
    await dir.create(recursive: true);
  }

  Future<void> _onUpgrade(Database db, int oldV, int newV) async {
    // Add ALTER TABLE / new index migration scripts here per version bump
  }
}
```

### 10.2 Backup Export JSON Schema

```json
{
  "export_version": 2,
  "exported_at": "2026-02-01T12:00:00Z",
  "tournament": {},
  "teams": [
    {
      "id": "uuid",
      "name": "Team Name",
      "photo_path": "/absolute/path/team_photos/uuid.jpg",
      "seed": 1
    }
  ],
  "rounds":    [],
  "matches":   [],
  "standings": []
}
```

> **Import note:** Photo files are NOT embedded in JSON. On import to a new device, any `photo_path` pointing to a non-existent file must be silently set to `null`. Import runs all inserts in one transaction. Conflict: prompt user — OVERWRITE existing tournament OR CANCEL.

---

## 11. BUSINESS RULES & CONSTRAINTS

- Cannot generate fixtures: `teams < 2` OR `tournament.status != SETUP`
- Cannot add, remove, or reorder teams once `tournament.status == ACTIVE`
- Team photo is **NEVER required** — `photo_path = null` is always valid
- Team photo can be added, changed, or removed at any time while `status == SETUP`
- Photo replacement: old file deleted from filesystem before new file saved
- Score edit is allowed on PLAYED matches — re-triggers full standings recompute
- CUP: next round generated only when ALL matches in current round are PLAYED
- LEAGUE `home_away=true`: generates `2*(N-1)` rounds; Matchday 1..N-1 then N..2N-2
- CUP `home_away=true`: 2nd leg auto-linked via `firstLegMatchId`; aggregate computed on 2nd leg score save
- BYE in cup: real team auto-advances — no match record inserted into DB
- Tournament delete: CASCADE removes rounds/matches/standings; `TeamRepository` deletes all photo files
- Standings tiebreaker order: `points DESC` → `goal_diff DESC` → `goals_for DESC` → `team_name ASC`
- Custom points constraint: `win_pts > draw_pts`, `draw_pts >= loss_pts` (validated in `CreateTournamentScreen`)
- `AggregateDrawException` triggers `forced_winner` selection — stored in `matches.forced_winner_id`; cup advancement uses `forced_winner_id` if set
- On JSON import to new device: any `photo_path` pointing to a non-existent file is silently set to `null`

---

## 12. PROJECT FILE STRUCTURE

```
lib/
 ├── main.dart
 ├── app.dart
 ├── core/
 │   ├── database/
 │   │   ├── database_helper.dart      # sqflite singleton, DDL strings, migrations
 │   │   └── db_constants.dart         # table name + column name constants
 │   └── errors/
 │       └── exceptions.dart           # AggregateDrawException
 ├── features/
 │   ├── tournament/
 │   │   ├── domain/tournament.dart    # Freezed model + enums
 │   │   ├── data/tournament_repository.dart
 │   │   └── presentation/
 │   │       ├── home_screen.dart
 │   │       └── create_tournament_screen.dart
 │   ├── team/
 │   │   ├── domain/team.dart          # Freezed model; photoPath nullable
 │   │   ├── data/
 │   │   │   ├── team_repository.dart
 │   │   │   └── team_photo_service.dart  # file I/O: pick, save, delete
 │   │   └── presentation/
 │   │       └── team_setup_screen.dart   # add/edit/reorder; photo picker
 │   ├── fixture/
 │   │   ├── algorithms/
 │   │   │   ├── league_generator.dart
 │   │   │   └── cup_generator.dart
 │   │   ├── domain/  round.dart, match.dart
 │   │   ├── data/    round_repository.dart, match_repository.dart
 │   │   └── presentation/
 │   │       ├── tournament_dashboard.dart
 │   │       └── round_screen.dart
 │   ├── match/
 │   │   └── presentation/
 │   │       ├── match_detail_screen.dart
 │   │       └── score_input_form.dart
 │   ├── standings/
 │   │   ├── algorithms/standings_computer.dart
 │   │   ├── data/standings_repository.dart    # uses JOIN query with photo_path
 │   │   └── presentation/standings_screen.dart
 │   └── bracket/
 │       └── presentation/
 │           ├── bracket_screen.dart
 │           └── bracket_painter.dart
 ├── providers/
 │   ├── tournament_providers.dart
 │   ├── team_providers.dart           # includes teamPhotoServiceProvider
 │   ├── match_providers.dart
 │   └── standings_providers.dart
 └── router/
     └── app_router.dart
```

---

## 13. IMPLEMENTATION PHASES (AI Planning Reference)

| Phase | Scope | Exit Criteria |
|---|---|---|
| P0 — Foundation | pubspec.yaml (minSdk=30), folder structure, DatabaseHelper, full DDL + indexes, team_photos dir init, db_constants.dart | App boots on Android 11+; nsl_data.db created; PRAGMA FK=ON; team_photos dir exists |
| P1 — Tournament CRUD | Tournament Freezed model + toMap/fromMap, TournamentRepository, tournamentListProvider, HomeScreen, CreateTournamentScreen with points validation | Create/list/delete tournaments; data persists across restarts |
| P2 — Team Management + Photo | Team Freezed model (photoPath nullable), TeamPhotoService (pick/save/delete), TeamRepository.upsertTeam, TeamSetupScreen with photo picker (Gallery/Camera/Skip), ReorderableListView for cup seeding | Add teams with optional photo; edit/remove photo; reorder seeds; photos persist as files |
| P3 — League Fixtures | league_generator.dart (circle method + shuffle), generateAndPersist(), roundsProvider, matchesProvider, RoundScreen | Fixtures generated; correct round count for single/home-away; displayed per round tab |
| P4 — Score Entry + Standings | MatchDetailScreen, ScoreInputForm (int validation), standings_computer.dart, standings JOIN query, standingsProvider, StandingsScreen showing team photo (nullable) + stats | Enter scores; standings recalculate; photo shown in standings row; null photo shows placeholder |
| P5 — Cup Bracket | cup_generator.dart (pow2 padding, seed pairing), BYE auto-advance, advanceCupRound, bracketProvider, BracketScreen + BracketPainter, tournament FINISHED on final | Full single-elim cup flow; winner advances correctly; final match finishes tournament |
| P6 — Home & Away | Second-leg generation, firstLegMatchId linking, resolveAggregate() + AggregateDrawException, forced_winner fallback, aggregate display in MatchDetailScreen | 2-legged ties resolve correctly; aggregate score displayed; draw exception handled |
| P7 — Export / Import + Polish | JSON export (share_plus), import with photo_path null-safety on missing files, conflict resolution dialog, settings screen | Backup/restore works; stale photo paths silently nulled on import |

---

*END OF TECHNICAL PRD — v2.0*
*UI/UX design rules, component specs, and theme tokens are in the companion UI Guide Rules document.*
