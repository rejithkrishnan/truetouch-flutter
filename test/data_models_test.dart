import 'package:flutter_test/flutter_test.dart';
import 'package:trutouch/core/services/localization_service.dart';
import 'package:trutouch/data/models/utils.dart';
import 'package:trutouch/data/models/module.dart';
import 'package:trutouch/data/models/content_item.dart';

void main() {
  group('Data Layer Tests', () {
    test('stripResPrefix correctly transforms Godot paths', () {
      expect(stripResPrefix('res://assets/images/cat.webp'), 'assets/images/cat.webp');
      expect(stripResPrefix('assets/audio/dog.mp3'), 'assets/audio/dog.mp3');
    });

    test('Module.fromJson parses correctly', () {
      final json = {
        "id": "board_book",
        "name": "Board Book",
        "icon": "assets/modules/board_book/icon.webp",
        "route": "/board-book",
        "dataPath": "assets/modules/board_book/content.json",
        "enabled": true
      };

      final module = Module.fromJson(json);
      expect(module.id, 'board_book');
      expect(module.name, 'Board Book');
      expect(module.enabled, isTrue);
    });

    test('ContentItem.fromJson strips Godot paths and parses optional fields', () {
      final json = {
        "id": "cat",
        "name": "Cat",
        "image": "res://assets/modules/board_book/images/farm_animals/cat.webp",
        "sound": "res://assets/modules/board_book/audio/sounds/cat.mp3",
        "video": "res://assets/modules/board_book/images/cat.mp4",
        "is_video": true,
        "min_age": 2,
      };

      final item = ContentItem.fromJson(json);
      expect(item.id, 'cat');
      expect(item.name, 'Cat');
      expect(item.imagePath, 'assets/modules/board_book/images/farm_animals/cat.webp');
      expect(item.soundPath, 'assets/modules/board_book/audio/sounds/cat.mp3');
      expect(item.videoPath, 'assets/modules/board_book/images/cat.mp4');
      expect(item.isVideo, isTrue);
      expect(item.minAge, 2);
    });

    test('LocalizationService loads offline translations for items, categories, and phrases', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final loc = LocalizationService.instance;
      await loc.load();

      expect(loc.languages.length, 16);
      expect(loc.itemName('lion', 'Lion', 'es'), 'León');
      expect(loc.itemName('lion', 'Lion', 'hi'), 'शेर');
      expect(loc.itemName('lion', 'Lion', 'ml'), 'സിംഹം');
      expect(loc.itemName('lion', 'Lion', 'bn'), 'সিংহ');
      expect(loc.itemName('lion', 'Lion', 'ta'), 'சிங்கம்');
      expect(loc.itemName('lion', 'Lion', 'zh'), '狮子');
      expect(loc.itemName('lion', 'Lion', 'ja'), 'ライオン');
      expect(loc.categoryName('wild_animals', 'Wild Animals', 'fr'), 'Animaux Sauvages');
      expect(loc.shapeLabel('yellow', 'Yellow', 'star', 'Star', 'en'), 'Yellow Star');
      expect(loc.shapeLabel('yellow', 'Yellow', 'star', 'Star', 'es'), 'Amarillo Estrella');
      expect(loc.shapeLabel('blue', 'Blue', 'circle', 'Circle', 'hi'), 'नीला गोला');
      expect(loc.shapeLabel('mint', 'Green', 'heart', 'Heart', 'ja', includeColor: false), 'ハート');
      expect(
        loc.phrase('congrats_learned', 'de', params: {'item': 'Löwe'}),
        'Herzlichen Glückwunsch! Du hast Löwe gelernt!',
      );
    });
  });
}
