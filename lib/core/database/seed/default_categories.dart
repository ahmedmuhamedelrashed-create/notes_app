/// Categories created on a fresh install. Ids are stable so the seeded rows
/// survive reinstalls and server round trips without duplicating.
///
/// [defaultKey] is a localization key: built-in categories show a translated
/// label, while categories the user creates only carry a plain name.
const defaultCategorySeeds = <({String id, String defaultKey})>[
  (id: 'cat_personal', defaultKey: 'categoryPersonal'),
  (id: 'cat_work', defaultKey: 'categoryWork'),
  (id: 'cat_ideas', defaultKey: 'categoryIdeas'),
];
