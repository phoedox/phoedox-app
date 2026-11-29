// Blocks from the knowledge graph (floor plan excerpt): the same source
// format as the web (web/src/blocks/floorplanblock.ts). Trees and racks come
// from the plugins com.phoedox.tree and com.phoedox.rack (ADR-0087).
// Parsing only, no widgets.

import 'interactive.dart' show blockLines, keyValue;

class PlanSpec {
  PlanSpec(this.plan, this.room, this.title, this.devices);
  final String plan, room, title;
  final bool devices;

  static PlanSpec parse(String src) {
    var plan = '', room = '', title = '';
    var devices = true;
    final doc = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
    for (final l in blockLines(src)) {
      final kv = keyValue(l, [
        'plan', 'grundriss', 'room', 'raum', 'title', 'titel', 'devices', //
        'geraete'
      ]);
      if (kv == null) {
        if (doc.hasMatch(l) && plan.isEmpty) {
          plan = l;
          continue;
        }
        throw const FormatException('floorplan.err_line');
      }
      switch (kv.$1) {
        case 'plan' || 'grundriss':
          if (!doc.hasMatch(kv.$2)) {
            throw const FormatException('floorplan.err_plan');
          }
          plan = kv.$2;
        case 'room' || 'raum':
          room = kv.$2;
        case 'devices' || 'geraete':
          devices =
              !RegExp(r'^(no|nein|false|off|0|aus)$', caseSensitive: false)
                  .hasMatch(kv.$2);
        default:
          title = kv.$2;
      }
    }
    if (plan.isEmpty) throw const FormatException('floorplan.err_plan');
    return PlanSpec(plan, room, title, devices);
  }
}

/// The room a block names (by name, case-insensitive, or by its entry).
Map<String, dynamic>? findRoom(List<Map<String, dynamic>> rooms, String name) {
  final n = name.trim().toLowerCase().replaceFirst('@', '');
  for (final r in rooms) {
    if ('${r['name'] ?? ''}'.toLowerCase() == n) return r;
  }
  for (final r in rooms) {
    if (r['entity'] == n) return r;
  }
  return null;
}
