# AlphaDex

AlphaDex is a high-performance Pokémon Pokedex and Team Builder application built with Flutter. This project allows users to explore Pokémon data and create custom teams with detailed statistics.

## Features

- Comprehensive Pokémon database with detailed information.
- Team Builder functionality to create and manage Pokémon teams.
- EV/IV sliders for customizing Pokémon stats.
- Validation to ensure total EV does not exceed 510.
- JSON serialization for models to facilitate data handling.

## Project Structure

```
AlphaDex
├── android
├── ios
├── lib
│   ├── main.dart
│   ├── models
│   │   ├── pokemon.dart
│   │   └── team.dart
│   ├── services
│   │   └── pokemon_service.dart
│   ├── screens
│   │   └── team_builder_screen.dart
│   ├── widgets
│   │   ├── ev_iv_slider.dart
│   │   └── pokemon_card.dart
│   └── utils
│       └── validators.dart
├── test
│   ├── models
│   │   └── pokemon_test.dart
│   └── services
│       └── pokemon_service_test.dart
├── pubspec.yaml
├── .gitignore
└── README.md
```

## Setup Instructions

1. Clone the repository:
   ```
   git clone https://github.com/yourusername/AlphaDex.git
   ```

2. Navigate to the project directory:
   ```
   cd AlphaDex
   ```

3. Install dependencies:
   ```
   flutter pub get
   ```

4. Run the application:
   ```
   flutter run
   ```

## Usage

- Launch the app to explore the Pokémon database.
- Use the Team Builder to create and customize your Pokémon teams.
- Adjust EV and IV values using the sliders and ensure your total EV does not exceed the limit.

## Contributing

Contributions are welcome! Please open an issue or submit a pull request for any enhancements or bug fixes.

## License

This project is licensed under the MIT License. See the LICENSE file for details.