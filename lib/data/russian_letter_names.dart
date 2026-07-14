/// Cómo se LLAMA cada letra del alfabeto ruso (como diríamos "be", "ce", "de"
/// en español), para no confundirla con el campo "sonido" del JSON, que es el
/// sonido que hace DENTRO de una palabra. Es una tabla fija: el alfabeto ruso
/// no cambia, así que no depende del JSON del usuario.
const Map<String, String> russianLetterNames = {
  'А': 'a',
  'Б': 'be',
  'В': 've',
  'Г': 'gue',
  'Д': 'de',
  'Е': 'ie',
  'Ё': 'io',
  'Ж': 'zhe',
  'З': 'ze',
  'И': 'i',
  'Й': 'i corta',
  'К': 'ka',
  'Л': 'el',
  'М': 'eme',
  'Н': 'ene',
  'О': 'o',
  'П': 'pe',
  'Р': 'erre',
  'С': 'ese',
  'Т': 'te',
  'У': 'u',
  'Ф': 'efe',
  'Х': 'ja',
  'Ц': 'tse',
  'Ч': 'che',
  'Ш': 'sha',
  'Щ': 'shcha',
  'Ъ': 'signo duro',
  'Ы': 'y',
  'Ь': 'signo blando',
  'Э': 'e',
  'Ю': 'yu',
  'Я': 'ya',
};

/// Devuelve el nombre de la letra (ej. "gue" para Г), o el campo sonido del
/// JSON si la letra no está en la tabla.
String letterName(String mayus, String fallbackSonido) {
  return russianLetterNames[mayus] ?? fallbackSonido;
}
