import 'package:flutter/widgets.dart';

/// Static catalogue behind the prototype. Everything here is the sample data
/// the design was drawn against — no service layer yet.
String photo(String name) => 'assets/photos/$name.jpg';

@immutable
class OnboardPage {
  const OnboardPage(this.title, this.body, this.cta);
  final String title;
  final String body;
  final String cta;
}

const onboarding = <OnboardPage>[
  OnboardPage(
    'Imagine your perfect room.',
    'Turn your existing space into something completely new with AI.',
    'Next',
  ),
  OnboardPage(
    'Design it your way.',
    'Choose the furniture, colors, styles and details you want.',
    'Next',
  ),
  OnboardPage(
    'Watch AI transform your space.',
    "Create realistic interior designs while keeping your room's structure intact.",
    'Get started',
  ),
];

@immutable
class RoomType {
  const RoomType(this.name, this.img);
  final String name;
  final String img;
}

const rooms = <RoomType>[
  RoomType('Bedroom', 'bedroom'),
  RoomType('Living Room', 'living-modern'),
  RoomType('Dining Room', 'kitchen-open'),
  RoomType('Home Office', 'luxe-console'),
  RoomType('Kitchen', 'kitchen-open'),
  RoomType('Studio', 'japandi'),
  RoomType('Kids Room', 'living-coastal'),
  RoomType('Gaming Room', 'media-room'),
  RoomType('Bathroom', 'entry'),
  RoomType('Other', 'rustic-den'),
];

@immutable
class Category {
  const Category(this.name, this.items);
  final String name;
  final List<String> items;
}

const furnitureCategories = <Category>[
  Category('Sleeping', [
    'Bed',
    'Nightstand',
    'Dresser',
    'Wardrobe',
    'Dressing Table',
  ]),
  Category('Seating', ['Sofa', 'Armchair', 'Gaming Chair', 'Bench', 'Ottoman']),
  Category('Tables & Workspaces', [
    'Dining Table',
    'Coffee Table',
    'Side Table',
    'Computer Desk',
    'Study Desk',
    'Gaming Desk',
  ]),
  Category('Storage', [
    'Bookshelf',
    'Cabinet',
    'TV Unit',
    'Storage Shelves',
    'Sideboard',
  ]),
  Category('Electronics', [
    'TV',
    'Computer',
    'Monitor',
    'Gaming Setup',
    'Speakers',
  ]),
];

const decorCategories = <Category>[
  Category('Lighting', [
    'Floor Lamp',
    'Table Lamp',
    'Pendant Light',
    'LED Lighting',
    'Wall Lights',
  ]),
  Category('Plants', ['Indoor Plants', 'Small Plants', 'Large Plants']),
  Category('Wall Decor', [
    'Paintings',
    'Wall Art',
    'Mirrors',
    'Wall Shelves',
    'Clocks',
  ]),
  Category('Soft Furnishings', ['Rugs', 'Curtains', 'Cushions', 'Throws']),
  Category('Accessories', ['Vases', 'Books', 'Candles', 'Decorative Objects']),
];

@immutable
class InteriorStyle {
  const InteriorStyle(this.name, this.desc, this.img);
  final String name;
  final String desc;
  final String img;
}

const styles = <InteriorStyle>[
  InteriorStyle(
    'Modern Minimalist',
    'Clean lines, calm surfaces, nothing spare.',
    'living-modern',
  ),
  InteriorStyle(
    'Scandinavian',
    'Bright, functional and naturally warm.',
    'living-coastal',
  ),
  InteriorStyle(
    'Japandi',
    'Japanese restraint meets Nordic comfort.',
    'japandi',
  ),
  InteriorStyle(
    'Luxury',
    'Deep materials, statement lighting, polish.',
    'luxe-console',
  ),
  InteriorStyle(
    'Mid-Century Modern',
    'Warm woods, tapered legs, easy curves.',
    'living-teal',
  ),
  InteriorStyle(
    'Industrial',
    'Raw texture, metal frames, open volume.',
    'lounge-dark',
  ),
  InteriorStyle(
    'Bohemian',
    'Layered pattern, plants, collected pieces.',
    'maximalist',
  ),
  InteriorStyle('Rustic', 'Timber, stone and firelight.', 'rustic-den'),
  InteriorStyle(
    'Gaming',
    'Focused lighting, dark surfaces, tech-first.',
    'media-room',
  ),
  InteriorStyle(
    'Traditional',
    'Classic proportion and considered detail.',
    'entry',
  ),
  InteriorStyle(
    'Contemporary',
    'Of-the-moment shapes and soft neutrals.',
    'kitchen-open',
  ),
  InteriorStyle('Cozy', 'Soft textiles, low light, deep seating.', 'rustic-den'),
];

@immutable
class Palette {
  const Palette(this.name, this.sub, this.swatches);
  final String name;
  final String sub;
  final List<Color> swatches;
}

const palettes = <Palette>[
  Palette('Warm Neutral', 'Ivory · Beige · Walnut', [
    Color(0xFFF5EAD8),
    Color(0xFFDCD3C4),
    Color(0xFF8C491A),
  ]),
  Palette('Soft Minimal', 'White · Light Grey · Oak', [
    Color(0xFFF9F4ED),
    Color(0xFFDCD3C4),
    Color(0xFFC0B6A5),
  ]),
  Palette('Earthy', 'Sand · Terracotta · Brown', [
    Color(0xFFEEE7DB),
    Color(0xFFC67139),
    Color(0xFF643312),
  ]),
  Palette('Moody', 'Charcoal · Walnut · Black', [
    Color(0xFF645C50),
    Color(0xFF402310),
    Color(0xFF2E2B25),
  ]),
  Palette('Fresh', 'White · Sage · Oak', [
    Color(0xFFF9F4ED),
    Color(0xFF8FA073),
    Color(0xFFC0B6A5),
  ]),
  Palette('Cool Modern', 'White · Grey · Blue', [
    Color(0xFFF9F4ED),
    Color(0xFFC0B6A5),
    Color(0xFF7D8FA1),
  ]),
];

@immutable
class Design {
  const Design({
    required this.id,
    required this.room,
    required this.style,
    required this.date,
    required this.img,
    required this.before,
    required this.height,
  });

  final String id;
  final String room;
  final String style;
  final String date;
  final String img;
  final String before;

  /// Masonry tile height, baked in so the two-column grid stays irregular.
  final double height;
}

const designs = <Design>[
  Design(
    id: 'd1',
    room: 'Bedroom',
    style: 'Scandinavian',
    date: 'Aug 24',
    img: 'bedroom',
    before: 'entry',
    height: 196,
  ),
  Design(
    id: 'd2',
    room: 'Living Room',
    style: 'Japandi',
    date: 'Aug 22',
    img: 'japandi',
    before: 'living-teal',
    height: 148,
  ),
  Design(
    id: 'd3',
    room: 'Gaming Room',
    style: 'Gaming',
    date: 'Aug 19',
    img: 'media-room',
    before: 'lounge-dark',
    height: 168,
  ),
  Design(
    id: 'd4',
    room: 'Living Room',
    style: 'Modern Minimalist',
    date: 'Aug 17',
    img: 'living-modern',
    before: 'maximalist',
    height: 210,
  ),
  Design(
    id: 'd5',
    room: 'Home Office',
    style: 'Luxury',
    date: 'Aug 12',
    img: 'luxe-console',
    before: 'rustic-den',
    height: 150,
  ),
  Design(
    id: 'd6',
    room: 'Kitchen',
    style: 'Contemporary',
    date: 'Aug 9',
    img: 'kitchen-open',
    before: 'entry',
    height: 190,
  ),
  Design(
    id: 'd7',
    room: 'Living Room',
    style: 'Coastal',
    date: 'Aug 4',
    img: 'living-coastal',
    before: 'maximalist',
    height: 164,
  ),
  Design(
    id: 'd8',
    room: 'Living Room',
    style: 'Bohemian',
    date: 'Jul 30',
    img: 'maximalist',
    before: 'living-teal',
    height: 200,
  ),
];

const generationStages = <String>[
  'Understanding your room…',
  'Planning the layout…',
  'Adding your furniture…',
  'Applying your style…',
  'Perfecting the lighting…',
  'Creating your final design…',
];

const lightingOptions = ['Natural', 'Warm', 'Cool', 'Dramatic'];
const moodOptions = ['Cozy', 'Bright', 'Calm', 'Luxurious', 'Energetic'];
const placementOptions = [
  'Let AI decide',
  'Follow room layout',
  'Custom placement',
];
const preserveOptions = [
  'Walls',
  'Windows',
  'Doors',
  'Flooring',
  'Ceiling',
  'Room proportions',
  'Camera angle',
];
const densityLabels = ['Minimal', 'Balanced', 'Full'];
const realismLabels = ['Realistic', 'Photorealistic', 'Highly photorealistic'];
const designTabs = ['All', 'Bedrooms', 'Living Rooms', 'Offices', 'Favorites'];

@immutable
class EditAction {
  const EditAction(this.key, this.desc, this.route);
  final String key;
  final String desc;
  final String route;
}

const editActions = <EditAction>[
  EditAction('Add', 'Add furniture or decor', '/addobj'),
  EditAction('Remove', 'Remove an object', '/removeobj'),
  EditAction('Replace', 'Replace an existing item', '/replaceobj'),
  EditAction('Change Color', 'Change wall or furniture color', '/colors'),
  EditAction('Restyle', 'Change the room style', '/style'),
  EditAction('Lighting', 'Change the lighting', '/prefs'),
  EditAction('Improve', 'Improve the overall design', '/generating'),
];

const replaceOptions = [
  'Modern Sofa',
  'Sectional Sofa',
  'Leather Sofa',
  'Minimal Sofa',
];

const sheetStyleOptions = ['Modern', 'Classic', 'Platform', 'Upholstered'];
const sheetMaterialOptions = ['Wood', 'Fabric', 'Leather'];
const sheetColorOptions = <MapEntry<String, Color>>[
  MapEntry('White', Color(0xFFF9F4ED)),
  MapEntry('Beige', Color(0xFFDCD3C4)),
  MapEntry('Grey', Color(0xFFA19786)),
  MapEntry('Brown', Color(0xFF643312)),
  MapEntry('Black', Color(0xFF2E2B25)),
];

const inspirationFilters = [
  'Trending',
  'Modern',
  'Minimal',
  'Luxury',
  'Cozy',
  'Gaming',
];
