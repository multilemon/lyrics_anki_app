import 'dart:convert';

class AnkiCollectionConfig {
  const AnkiCollectionConfig._();

  static const String schemaDdl = '''
    CREATE TABLE col (
        id integer primary key,
        crt integer not null,
        mod integer not null,
        scm integer not null,
        ver integer not null,
        dty integer not null,
        usn integer not null,
        ls integer not null,
        conf text not null,
        models text not null,
        decks text not null,
        dconf text not null,
        tags text not null
    );
    CREATE TABLE notes (
        id integer primary key,
        guid text not null,
        mid integer not null,
        mod integer not null,
        usn integer not null,
        tags text not null,
        flds text not null,
        sfld integer not null,
        csum integer not null,
        flags integer not null,
        data text not null
    );
    CREATE TABLE cards (
        id integer primary key,
        nid integer not null,
        did integer not null,
        ord integer not null,
        mod integer not null,
        usn integer not null,
        type integer not null,
        queue integer not null,
        due integer not null,
        ivl integer not null,
        factor integer not null,
        reps integer not null,
        lapses integer not null,
        left integer not null,
        odue integer not null,
        odid integer not null,
        flags integer not null,
        data text not null
    );
    CREATE TABLE revlog (
        id integer primary key,
        cid integer not null,
        usn integer not null,
        ease integer not null,
        ivl integer not null,
        lastIvl integer not null,
        factor integer not null,
        time integer not null,
        type integer not null
    );
    CREATE TABLE graves (
        usn integer not null,
        oid integer not null,
        type integer not null
    );
  ''';

  static String buildModelsJson({
    required int now,
    required int deckId,
    required int modelId,
  }) {
    final models = {
      '$modelId': {
        'id': modelId,
        'name': 'HanaUta Basic',
        'type': 0,
        'mod': now,
        'usn': -1,
        'sortf': 0,
        'did': deckId,
        'tmpls': <Map<String, Object?>>[
          {
            'name': 'Card 1',
            'ord': 0,
            'qfmt': '{{Front}}',
            'afmt': '{{FrontSide}}<hr id=answer>{{Back}}',
            'bqfmt': '',
            'bafmt': '',
            'did': null,
          },
        ],
        'flds': <Map<String, Object?>>[
          {
            'name': 'Front',
            'ord': 0,
            'sticky': false,
            'rtl': false,
            'font': 'Arial',
            'size': 20,
            'media': <dynamic>[],
          },
          {
            'name': 'Back',
            'ord': 1,
            'sticky': false,
            'rtl': false,
            'font': 'Arial',
            'size': 20,
            'media': <dynamic>[],
          },
        ],
        'css':
            '.card { font-family: arial; font-size: 20px; '
            'text-align: center; color: black; background-color: white; }',
        'latexPre':
            '\\documentclass[12pt]{article}\n'
            '\\special{papersize=3in,5in}\n'
            '\\usepackage[utf8]{inputenc}\n'
            '\\usepackage{amssymb,amsmath}\n'
            '\\pagestyle{empty}\n'
            '\\setlength{\\parindent}{0in}\n'
            '\\begin{document}\n',
        'latexPost': r'\end{document}',
        'latexSvg': false,
        'req': [
          [
            0,
            'all',
            [0],
          ],
        ],
      },
    };
    return jsonEncode(models);
  }

  static String buildDecksJson({
    required int now,
    required int deckId,
    required String deckName,
  }) {
    final decks = {
      '$deckId': {
        'id': deckId,
        'mod': now,
        'name': deckName,
        'usn': -1,
        'lrnToday': [0, 0],
        'revToday': [0, 0],
        'newToday': [0, 0],
        'timeToday': [0, 0],
        'collapsed': false,
        'browserCollapsed': false,
        'desc': 'Created by HanaUta',
        'dyn': 0,
        'conf': 1,
        'extendNew': 10,
        'extendRev': 50,
      },
      '1': {
        'id': 1,
        'name': 'Default',
        'mod': now,
        'conf': 1,
        'usn': -1,
        'desc': '',
        'dyn': 0,
        'collapsed': false,
        'extendNew': 10,
        'extendRev': 50,
        'newToday': [0, 0],
        'timeToday': [0, 0],
        'revToday': [0, 0],
        'lrnToday': [0, 0],
        'browserCollapsed': false,
      },
    };
    return jsonEncode(decks);
  }

  static String buildDeckConfJson({required int now}) {
    final dconf = {
      '1': {
        'id': 1,
        'mod': now,
        'name': 'Default',
        'usn': -1,
        'maxTaken': 60,
        'autoplay': true,
        'timer': 0,
        'replayq': true,
        'new': {
          'bury': false,
          'delays': [1, 10],
          'initialFactor': 2500,
          'ints': [1, 4, 7],
          'order': 1,
          'perDay': 20,
        },
        'rev': {
          'bury': false,
          'ease4': 1.3,
          'fuzz': 0.05,
          'ivlFct': 1,
          'maxIvl': 36500,
          'minSpace': 1,
          'perDay': 200,
        },
        'lapse': {
          'delays': [10],
          'leechAction': 1,
          'leechFails': 8,
          'minInt': 1,
          'mult': 0,
        },
      },
    };
    return jsonEncode(dconf);
  }
}
