import '../models/recipe.dart';

const List<Recipe> sampleRecipes = <Recipe>[
  Recipe(
    id: 'fluffy-pancakes',
    name: 'Fluffy Pancakes',
    emoji: '🥞',
    category: 'Breakfast',
    minutes: 20,
    servings: 4,
    description:
        'Light, tall pancakes with crisp edges. A weekend staple that comes '
        'together from pantry basics.',
    ingredients: <String>[
      '2 cups all-purpose flour',
      '2 tbsp sugar',
      '2 tsp baking powder',
      '1/2 tsp salt',
      '2 eggs',
      '1 1/2 cups milk',
      '3 tbsp melted butter',
    ],
    steps: <String>[
      'Whisk the flour, sugar, baking powder, and salt in a large bowl.',
      'Beat the eggs, milk, and melted butter together in a jug.',
      'Pour the wet ingredients into the dry and stir until just combined. '
          'A few lumps are fine.',
      'Cook ladlefuls on a hot buttered pan for 2 minutes per side, until '
          'golden and puffed.',
    ],
  ),
  Recipe(
    id: 'avocado-toast',
    name: 'Avocado Toast',
    emoji: '🥑',
    category: 'Breakfast',
    minutes: 10,
    servings: 2,
    description:
        'Crunchy sourdough piled with lemony smashed avocado, chili flakes, '
        'and an optional jammy egg.',
    ingredients: <String>[
      '2 thick slices sourdough',
      '1 ripe avocado',
      '1/2 lemon, juiced',
      'Pinch of chili flakes',
      'Flaky salt and black pepper',
      '2 soft-boiled eggs (optional)',
    ],
    steps: <String>[
      'Toast the sourdough until deeply golden.',
      'Smash the avocado with lemon juice, salt, and pepper.',
      'Spread over the toast and finish with chili flakes.',
      'Top with halved soft-boiled eggs if you like.',
    ],
  ),
  Recipe(
    id: 'chicken-curry',
    name: 'Chicken Curry',
    emoji: '🍛',
    category: 'Dinner',
    minutes: 40,
    servings: 4,
    description:
        'A cozy one-pot curry with tender chicken, coconut milk, and plenty '
        'of warm spice. Serve over rice.',
    ingredients: <String>[
      '1 1/2 lb chicken thighs, cubed',
      '1 onion, diced',
      '3 cloves garlic, minced',
      '1 tbsp curry powder',
      '1 can (14 oz) coconut milk',
      '1 cup chicken stock',
      '2 cups cooked rice',
    ],
    steps: <String>[
      'Brown the chicken in a heavy pot, then set aside.',
      'Soften the onion and garlic in the same pot.',
      'Stir in the curry powder and cook for 30 seconds until fragrant.',
      'Return the chicken with coconut milk and stock. Simmer for 25 minutes.',
      'Season to taste and spoon over warm rice.',
    ],
  ),
  Recipe(
    id: 'margherita-pizza',
    name: 'Margherita Pizza',
    emoji: '🍕',
    category: 'Dinner',
    minutes: 35,
    servings: 3,
    description:
        'Blistered crust, bright tomato sauce, fresh mozzarella, and basil. '
        'Simple ingredients, maximum flavor.',
    ingredients: <String>[
      '1 lb pizza dough',
      '1/2 cup crushed tomatoes',
      '8 oz fresh mozzarella, torn',
      'Handful of fresh basil',
      '2 tbsp olive oil',
      'Pinch of salt',
    ],
    steps: <String>[
      'Heat the oven as high as it will go with a stone or tray inside.',
      'Stretch the dough into a thin round.',
      'Spread with tomatoes and scatter over the mozzarella.',
      'Bake for 8 to 10 minutes until the crust is charred in spots.',
      'Finish with basil, olive oil, and salt.',
    ],
  ),
  Recipe(
    id: 'caesar-salad',
    name: 'Caesar Salad',
    emoji: '🥗',
    category: 'Lunch',
    minutes: 15,
    servings: 2,
    description:
        'Crisp romaine tossed in a punchy, creamy dressing with garlicky '
        'croutons and a snow of parmesan.',
    ingredients: <String>[
      '1 head romaine, chopped',
      '1 cup bread cubes',
      '1/3 cup grated parmesan',
      '1/4 cup mayonnaise',
      '1 clove garlic, minced',
      '1 tbsp lemon juice',
      '1 tsp Dijon mustard',
    ],
    steps: <String>[
      'Toast the bread cubes in olive oil until golden.',
      'Whisk the mayonnaise, garlic, lemon, mustard, and half the parmesan.',
      'Toss the romaine with enough dressing to coat.',
      'Top with croutons and the remaining parmesan.',
    ],
  ),
  Recipe(
    id: 'tomato-soup',
    name: 'Roasted Tomato Soup',
    emoji: '🍲',
    category: 'Lunch',
    minutes: 30,
    servings: 4,
    description:
        'Sweet roasted tomatoes blended silky smooth with garlic and a swirl '
        'of cream. Perfect with grilled cheese.',
    ingredients: <String>[
      '2 lb ripe tomatoes, halved',
      '1 onion, quartered',
      '4 cloves garlic',
      '2 tbsp olive oil',
      '2 cups vegetable stock',
      '1/4 cup cream',
      'Salt and pepper',
    ],
    steps: <String>[
      'Roast the tomatoes, onion, and garlic in olive oil at 425F for 20 '
          'minutes.',
      'Transfer to a pot and add the stock.',
      'Blend until smooth, then stir in the cream.',
      'Season to taste and warm gently before serving.',
    ],
  ),
  Recipe(
    id: 'chocolate-cake',
    name: 'Chocolate Cake',
    emoji: '🍰',
    category: 'Dessert',
    minutes: 60,
    servings: 8,
    description:
        'A rich, fudgy chocolate layer cake with glossy frosting. The '
        'birthday cake everyone requests.',
    ingredients: <String>[
      '1 3/4 cups flour',
      '1 1/2 cups sugar',
      '3/4 cup cocoa powder',
      '2 tsp baking soda',
      '2 eggs',
      '1 cup buttermilk',
      '1 cup hot coffee',
      '1 cup butter, softened',
    ],
    steps: <String>[
      'Heat the oven to 350F and butter two round cake pans.',
      'Whisk the dry ingredients together.',
      'Beat in the eggs, buttermilk, and butter, then stir in the hot coffee.',
      'Divide between the pans and bake for 30 minutes.',
      'Cool completely before stacking and frosting.',
    ],
  ),
  Recipe(
    id: 'berry-smoothie',
    name: 'Berry Smoothie',
    emoji: '🥤',
    category: 'Snack',
    minutes: 5,
    servings: 2,
    description:
        'A thick, frosty blend of mixed berries, banana, and yogurt. Ready '
        'before your toast pops.',
    ingredients: <String>[
      '1 cup frozen mixed berries',
      '1 banana',
      '1/2 cup Greek yogurt',
      '1/2 cup milk',
      '1 tsp honey',
    ],
    steps: <String>[
      'Add all ingredients to a blender.',
      'Blend on high until completely smooth.',
      'Add a splash more milk if it is too thick.',
      'Pour into glasses and serve right away.',
    ],
  ),
];
