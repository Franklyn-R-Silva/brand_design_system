// Pure Dart, without dart:ui: the generator runs under `dart run`.

final _hex = RegExp(r'^#[0-9a-fA-F]{6}$');
final _reference = RegExp(r'^\{([^{}]+)\}$');

/// The `0xRRGGBB` of a `#rrggbb` [text], or null when it is anything else.
int? parseHexColor(String text) =>
    _hex.hasMatch(text) ? int.parse(text.substring(1), radix: 16) : null;

/// The token path in a Design Tokens reference, `color.brand` in
/// `{color.brand}`, or null when [text] is not one.
String? referencedToken(String text) => _reference.firstMatch(text)?[1];

/// The `0xRRGGBB` of the color token at [path], such as `color.brand.600`, in
/// [tokens], a W3C Design Tokens (DTCG 2025.10) file. Aliases are followed.
///
/// Throws a [FormatException] that names the token, after the aliases that led
/// to it, when it is not there or is not an opaque color.
int tokenColor(Map<String, Object?> tokens, String path) {
  final visited = <String>{};
  Never fail(String reason) =>
      throw FormatException('token ${visited.join(' -> ')}: $reason');
  Never wrongType(Object? type) => fail(
    type == null ? r'no $type, not a color' : '\$type is $type, not color',
  );

  var name = path;
  while (true) {
    if (!visited.add(name)) fail('an alias cycle, back to $name');
    Object? node = tokens;
    var type = tokens[r'$type'];
    for (final segment in name.split('.')) {
      // The other $ names are properties, such as $extensions, not tokens.
      final isName = !segment.startsWith(r'$') || segment == r'$root';
      node = isName && node is Map<String, Object?> ? node[segment] : null;
      if (node is Map<String, Object?>) type = node[r'$type'] ?? type;
    }
    if (node is! Map<String, Object?>) fail('not in the tokens file');
    if (!node.containsKey(r'$value')) fail(r'a group, not a token: no $value');

    final value = node[r'$value'];
    final target = value is String ? referencedToken(value) : null;
    if (target == null) {
      if (type != 'color') wrongType(type);
      return _color(value, fail);
    }
    // An alias without its own type has its target's, not its group's.
    final ownType = node[r'$type'];
    if (ownType != null && ownType != 'color') wrongType(ownType);
    name = target;
  }
}

int _color(Object? value, Never Function(String reason) fail) {
  if (value is String) {
    return parseHexColor(value) ?? fail('not a #rrggbb color: "$value"');
  }
  if (value is! Map<String, Object?>) fail('not a color: $value');
  final alpha = value['alpha'] ?? 1;
  if (alpha != 1) fail('not an opaque color: alpha is $alpha');

  final space = value['colorSpace'];
  if (space is! String) fail('not a color: no colorSpace');
  if (space != 'srgb') {
    final hex = value['hex'];
    return (hex is String ? parseHexColor(hex) : null) ??
        fail('colorSpace $space needs a #rrggbb "hex"');
  }
  final components = value['components'];
  if (components is! List<Object?> || components.length != 3) {
    fail('not three srgb components: $components');
  }
  var rgb = 0;
  for (final component in components) {
    // The format's keyword for a missing component, which counts as 0.
    final c = component == 'none' ? 0 : component;
    if (c is! num || c < 0 || c > 1) {
      fail('not an srgb component from 0 to 1: $component');
    }
    rgb = rgb << 8 | (c * 255).round();
  }
  return rgb;
}
