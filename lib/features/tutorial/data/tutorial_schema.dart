import 'package:sqflite/sqflite.dart';
import '../../../core/database/module_schema.dart';
import '../../../core/utils/date_format_fr.dart';
import '../models/guide_options.dart';

/// Schéma de base de données pour le module Tutorial (Guides).
///
/// Gère la création et les migrations des tables:
/// - `guides_tutoriels`: fiches guides (officiel ou utilisateur).
/// - `guides_etapes`: étapes ordonnées d'un guide.
///
/// NOTE:
/// Les tables font référence à `users(id)` et `guides_tutoriels(id)` avec
/// `ON DELETE CASCADE` pour garantir l'intégrité des données.
class TutorialSchema implements ModuleSchema {
  @override
  String get moduleName => 'tutorial';

  @override
  Future<void> onCreate(Database db) async {
    // 1. Table guides_tutoriels
    await db.execute('''
      CREATE TABLE IF NOT EXISTS guides_tutoriels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
        author_name TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        linked_tool TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );
    ''');

    // 2. Table guides_etapes
    await db.execute('''
      CREATE TABLE IF NOT EXISTS guides_etapes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        guide_id INTEGER NOT NULL REFERENCES guides_tutoriels(id) ON DELETE CASCADE,
        position INTEGER NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL
      );
    ''');

    // 3. Index sur guide_id pour accélérer les requêtes par guide
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_guides_etapes_guide_id
      ON guides_etapes(guide_id);
    ''');

    await _seedOfficialGuides(db);
  }

  @override
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Exécute la même création idempotente : les installations existantes
    // récupèrent les tables quand le responsable d'intégration bumpe _dbVersion.
    await onCreate(db);
  }

  /// Seme les 3 guides officiels uniquement s'il n'en existe aucun
  /// avec user_id NULL (guides officiels).
  Future<void> _seedOfficialGuides(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM guides_tutoriels WHERE user_id IS NULL',
      ),
    );
    if (count != null && count > 0) return;

    final now = DateFormatFr.toIso(DateTime.now());

    final guides = [
      {
        'title': 'Choisir un sol plat',
        'category': GuideCategory.installation,
        'difficulty': GuideDifficulty.beginner,
        'duration_minutes': 4,
        'linked_tool': GuideTool.bubbleLevel,
        'steps': [
          {
            'position': 1,
            'title': 'Observer le terrain',
            'content':
                'Repérez une zone naturellement plane, sans racines ni pierres saillantes.',
          },
          {
            'position': 2,
            'title': 'Poser le téléphone',
            'content':
                'Placez le téléphone à plat sur le sol à l’endroit choisi.',
          },
          {
            'position': 3,
            'title': 'Vérifier plusieurs points',
            'content':
                'Déplacez le téléphone à différents endroits et confirmez que la bulle reste centrée.',
          },
        ],
      },
      {
        'title': 'Monter une tente sous la pluie',
        'category': GuideCategory.installation,
        'difficulty': GuideDifficulty.intermediate,
        'duration_minutes': 7,
        'linked_tool': null,
        'steps': [
          {
            'position': 1,
            'title': 'Déballer l’abri',
            'content':
                'Sortez la tente de son sac et étalez le tapis de sol sur un emplacement sec.',
          },
          {
            'position': 2,
            'title': 'Monter l’armature',
            'content':
                'Insérez les arceaux dans les gaines et fixez-les aux coins du tapis.',
          },
          {
            'position': 3,
            'title': 'Tendre la toile extérieure',
            'content':
                'Posez le double-toit par-dessus et fixez chaque hauban pour évacuer l’eau de pluie.',
          },
          {
            'position': 4,
            'title': 'Installer la tente intérieure',
            'content':
                'Accrochez la chambre intérieure sous l’abri, sans qu’elle touche la toile extérieure.',
          },
          {
            'position': 5,
            'title': 'Vérifier l’étanchéité',
            'content':
                'Assurez-vous que les coutures sont bien orientées et qu’aucune entrée d’eau ne reste.',
          },
        ],
      },
      {
        'title': 'Respecter le terrain',
        'category': GuideCategory.safety,
        'difficulty': GuideDifficulty.intermediate,
        'duration_minutes': 6,
        'linked_tool': null,
        'steps': [
          {
            'position': 1,
            'title': 'Choisir un emplacement autorisé',
            'content':
                'Installez-vous uniquement sur une zone de bivouac prévue, loin des zones protégées.',
          },
          {
            'position': 2,
            'title': 'Ne laisser aucune trace',
            'content':
                'Ramenez tous vos déchets, même biodégradables, et ne détériorez pas la végétation.',
          },
          {
            'position': 3,
            'title': 'Éteindre le feu complètement',
            'content':
                'Éteignez le feu avec de l’eau ou du sable et vérifiez qu’il ne reste aucune braise avant de partir.',
          },
        ],
      },
    ];

    for (final guide in guides) {
      final guideId = await db.insert(
        'guides_tutoriels',
        {
          'user_id': null,
          'author_name': 'CampSense',
          'title': guide['title'],
          'category': guide['category'],
          'difficulty': guide['difficulty'],
          'duration_minutes': guide['duration_minutes'],
          'linked_tool': guide['linked_tool'],
          'created_at': now,
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      for (final step in guide['steps'] as List<Map<String, dynamic>>) {
        await db.insert(
          'guides_etapes',
          {
            'guide_id': guideId,
            'position': step['position'],
            'title': step['title'],
            'content': step['content'],
          },
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      }
    }
  }
}
