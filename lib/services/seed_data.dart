import '../models/ingredient.dart';
import '../models/recipe.dart';

const List<Recipe> seedRecipes = [
  Recipe(
    name: 'Palačinke',
    category: 'Doručak',
    servings: 4,
    prepTime: 25,
    instructions: '1. Pomiješaj brašno, jaja, mlijeko i so u glatko tijesto.\n'
        '2. Dodaj ulje i ostavi tijesto da odstoji 10 minuta.\n'
        '3. Peci tanke palačinke na zagrijanoj tavi s obje strane.\n'
        '4. Posluži s medom ili džemom.',
    ingredients: [
      Ingredient(name: 'brašno', quantity: 200, unit: 'g'),
      Ingredient(name: 'mlijeko', quantity: 400, unit: 'ml'),
      Ingredient(name: 'jaja', quantity: 2, unit: 'kom'),
      Ingredient(name: 'ulje', quantity: 2, unit: 'kašika'),
      Ingredient(name: 'so', quantity: 0.5, unit: 'kašičica'),
    ],
  ),
  Recipe(
    name: 'Omlet sa sirom',
    category: 'Doručak',
    servings: 2,
    prepTime: 10,
    instructions: '1. Umuti jaja s mlijekom i solju.\n'
        '2. Zagrij ulje u tavi i uspi smjesu.\n'
        '3. Kad se omlet stegne, pospi sirom i preklopi.\n'
        '4. Peci još minutu i posluži toplo.',
    ingredients: [
      Ingredient(name: 'jaja', quantity: 4, unit: 'kom'),
      Ingredient(name: 'sir', quantity: 60, unit: 'g'),
      Ingredient(name: 'mlijeko', quantity: 2, unit: 'kašika'),
      Ingredient(name: 'ulje', quantity: 1, unit: 'kašika'),
      Ingredient(name: 'so', quantity: 0.5, unit: 'kašičica'),
    ],
  ),
  Recipe(
    name: 'Ovsena kaša sa bananom',
    category: 'Doručak',
    servings: 2,
    prepTime: 10,
    instructions: '1. Zagrij mlijeko u šerpici.\n'
        '2. Dodaj ovsene pahuljice i kuhaj 5 minuta uz miješanje.\n'
        '3. Naseckaj bananu i stavi na kašu.\n'
        '4. Dodaj med i posluži.',
    ingredients: [
      Ingredient(name: 'ovsene pahuljice', quantity: 100, unit: 'g'),
      Ingredient(name: 'mlijeko', quantity: 300, unit: 'ml'),
      Ingredient(name: 'banana', quantity: 1, unit: 'kom'),
      Ingredient(name: 'med', quantity: 1, unit: 'kašika'),
    ],
  ),
  Recipe(
    name: 'Pileća supa',
    category: 'Ručak',
    servings: 4,
    prepTime: 60,
    instructions: '1. Stavi pileće meso u lonac s hladnom vodom i prokuhaj.\n'
        '2. Dodaj narezan luk, mrkvu i krompir.\n'
        '3. Kuhaj na tihoj vatri oko 45 minuta.\n'
        '4. Posoli i posluži vruće.',
    ingredients: [
      Ingredient(name: 'pileće meso', quantity: 500, unit: 'g'),
      Ingredient(name: 'mrkva', quantity: 2, unit: 'kom'),
      Ingredient(name: 'krompir', quantity: 2, unit: 'kom'),
      Ingredient(name: 'luk', quantity: 1, unit: 'kom'),
      Ingredient(name: 'voda', quantity: 1500, unit: 'ml'),
      Ingredient(name: 'so', quantity: 1, unit: 'kašičica'),
    ],
  ),
  Recipe(
    name: 'Bosanski grah',
    category: 'Ručak',
    servings: 4,
    prepTime: 90,
    instructions: '1. Grah potopi preko noći, pa ocijedi.\n'
        '2. Kuhaj ga u svježoj vodi dok ne omekša.\n'
        '3. Na ulju propirjaj luk i mrkvu, dodaj začinsku papriku.\n'
        '4. Dodaj zapršku u grah, posoli i kuhaj još 15 minuta.',
    ingredients: [
      Ingredient(name: 'grah', quantity: 400, unit: 'g'),
      Ingredient(name: 'luk', quantity: 1, unit: 'kom'),
      Ingredient(name: 'mrkva', quantity: 1, unit: 'kom'),
      Ingredient(name: 'ulje', quantity: 2, unit: 'kašika'),
      Ingredient(name: 'začinska paprika', quantity: 1, unit: 'kašičica'),
      Ingredient(name: 'so', quantity: 1, unit: 'kašičica'),
      Ingredient(name: 'voda', quantity: 1500, unit: 'ml'),
    ],
  ),
  Recipe(
    name: 'Špagete bolonjez',
    category: 'Ručak',
    servings: 4,
    prepTime: 45,
    instructions: '1. Na ulju propirjaj sitno sjeckan luk.\n'
        '2. Dodaj mljeveno meso i peci dok ne porumeni.\n'
        '3. Dodaj pasirani paradajz, posoli i krčkaj 25 minuta.\n'
        '4. Skuhaj špagete i posluži s umakom.',
    ingredients: [
      Ingredient(name: 'špagete', quantity: 400, unit: 'g'),
      Ingredient(name: 'mljeveno meso', quantity: 400, unit: 'g'),
      Ingredient(name: 'luk', quantity: 1, unit: 'kom'),
      Ingredient(name: 'pasirani paradajz', quantity: 400, unit: 'g'),
      Ingredient(name: 'ulje', quantity: 2, unit: 'kašika'),
      Ingredient(name: 'so', quantity: 1, unit: 'kašičica'),
    ],
  ),
  Recipe(
    name: 'Tuna salata',
    category: 'Večera',
    servings: 2,
    prepTime: 15,
    instructions: '1. Operi i naseckaj salatu, paradajz i krastavac.\n'
        '2. Dodaj ocijeđenu tunu.\n'
        '3. Začini maslinovim uljem i solju.\n'
        '4. Lagano promiješaj i posluži.',
    ingredients: [
      Ingredient(name: 'tuna', quantity: 160, unit: 'g'),
      Ingredient(name: 'zelena salata', quantity: 1, unit: 'kom'),
      Ingredient(name: 'paradajz', quantity: 2, unit: 'kom'),
      Ingredient(name: 'krastavac', quantity: 1, unit: 'kom'),
      Ingredient(name: 'maslinovo ulje', quantity: 1, unit: 'kašika'),
      Ingredient(name: 'so', quantity: 0.5, unit: 'kašičica'),
    ],
  ),
  Recipe(
    name: 'Sirnica',
    category: 'Večera',
    servings: 6,
    prepTime: 70,
    instructions: '1. Pomiješaj sir, jaja i jogurt u nadjev.\n'
        '2. Svaku koru premaži uljem i stavi nadjev.\n'
        '3. Urolaj kore i slaži ih u podmazan pleh.\n'
        '4. Peci na 200 °C oko 40 minuta do zlatne boje.',
    ingredients: [
      Ingredient(name: 'kore za pitu', quantity: 500, unit: 'g'),
      Ingredient(name: 'sir', quantity: 400, unit: 'g'),
      Ingredient(name: 'jaja', quantity: 2, unit: 'kom'),
      Ingredient(name: 'jogurt', quantity: 200, unit: 'ml'),
      Ingredient(name: 'ulje', quantity: 100, unit: 'ml'),
    ],
  ),
  Recipe(
    name: 'Pečena piletina s krompirom',
    category: 'Večera',
    servings: 4,
    prepTime: 60,
    instructions: '1. Operi pileće batake i oljušti krompir.\n'
        '2. Sve stavi u tepsiju, dodaj ulje, papriku i so.\n'
        '3. Dobro promiješaj da se začini rasporede.\n'
        '4. Peci na 200 °C oko 50 minuta, jednom okreni.',
    ingredients: [
      Ingredient(name: 'pileći batak', quantity: 800, unit: 'g'),
      Ingredient(name: 'krompir', quantity: 800, unit: 'g'),
      Ingredient(name: 'ulje', quantity: 3, unit: 'kašika'),
      Ingredient(name: 'začinska paprika', quantity: 1, unit: 'kašičica'),
      Ingredient(name: 'so', quantity: 1, unit: 'kašičica'),
    ],
  ),
  Recipe(
    name: 'Voćna salata',
    category: 'Desert',
    servings: 4,
    prepTime: 10,
    instructions: '1. Operi i oljušti voće.\n'
        '2. Nareži jabuke, banane i narandže na kockice.\n'
        '3. Dodaj jagode i med.\n'
        '4. Promiješaj i ohladi prije posluživanja.',
    ingredients: [
      Ingredient(name: 'jabuka', quantity: 2, unit: 'kom'),
      Ingredient(name: 'banana', quantity: 2, unit: 'kom'),
      Ingredient(name: 'narandža', quantity: 2, unit: 'kom'),
      Ingredient(name: 'jagode', quantity: 200, unit: 'g'),
      Ingredient(name: 'med', quantity: 1, unit: 'kašika'),
    ],
  ),
  Recipe(
    name: 'Čokoladni puding',
    category: 'Desert',
    servings: 4,
    prepTime: 15,
    instructions: '1. Odvoji malo hladnog mlijeka i u njemu razmuti škrob.\n'
        '2. Ostatak mlijeka zagrij sa šećerom i kakaom.\n'
        '3. Uspi razmućeni škrob i kuhaj uz miješanje dok se ne zgusne.\n'
        '4. Prelij u čaše i ohladi u frižideru.',
    ingredients: [
      Ingredient(name: 'mlijeko', quantity: 500, unit: 'ml'),
      Ingredient(name: 'šećer', quantity: 3, unit: 'kašika'),
      Ingredient(name: 'kakao', quantity: 2, unit: 'kašika'),
      Ingredient(name: 'kukuruzni škrob', quantity: 3, unit: 'kašika'),
    ],
  ),
];