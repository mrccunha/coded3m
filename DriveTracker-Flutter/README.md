# DriveTracker Flutter

Versão Flutter do app DriveTracker para controle de motoristas, percursos e velocidade com suporte a CarPlay.

## Tecnologias

| Camada | Tecnologia |
|---|---|
| UI | Flutter (Material 3) |
| CarPlay | flutter_carplay (iOS) |
| Localização | geolocator |
| Persistência | sqflite (SQLite) |
| Mapas | flutter_map (OpenStreetMap) |
| Estado | provider (ChangeNotifier) |

## Funcionalidades

- **Cadastro de motoristas**: nome, CNH (número + categoria), foto
- **Viagem em tempo real**: iniciar/encerrar, gauge de velocidade animado
- **Monitoramento**: vel. máxima e mínima com coordenadas GPS exatas
- **CarPlay**: seleção de motorista + painel ao vivo na tela do carro
- **Histórico**: mapa com rota, pins de início/fim/vel.máx/vel.mín, tabela de pontos

## Como rodar

```bash
cd DriveTracker-Flutter
flutter pub get
flutter run          # Android ou iOS
```

### Para CarPlay (iOS)

1. Abra `ios/Runner.xcworkspace` no Xcode
2. Em *Signing & Capabilities*, adicione a capability **CarPlay**
3. Compile e rode no device ou simulador
4. No simulador: *I/O > External Displays > CarPlay*

## Estrutura

```
lib/
├── main.dart                     # Entry point + init CarPlay
├── app.dart                      # MaterialApp + MultiProvider
├── models/                       # Driver, Trip, RoutePoint (Dart puro)
├── services/
│   ├── database_service.dart     # sqflite CRUD
│   ├── location_service.dart     # geolocator wrapper
│   └── trip_manager.dart         # lógica de viagem (ChangeNotifier)
├── providers/
│   ├── drivers_provider.dart     # CRUD motoristas
│   └── trips_provider.dart       # lista/filtro viagens
├── screens/
│   ├── home_screen.dart          # NavigationBar raiz
│   ├── dashboard/                # Gauge + cards + iniciar/encerrar
│   ├── drivers/                  # Lista, cadastro, detalhe
│   └── trips/                    # Lista, detalhe, mapa
├── widgets/                      # SpeedGauge, StatCard, DriverRow, TripRow
└── carplay/
    └── carplay_controller.dart   # flutter_carplay templates
ios/Runner/
├── Info.plist                    # Permissões + CPSupportedTemplates
└── AppDelegate.swift             # Delegate de cena CarPlay
```

## Permissões necessárias

| Permissão | Plataforma |
|---|---|
| Localização "Sempre" | iOS + Android |
| Câmera / Galeria | iOS + Android |
| Foreground Service (location) | Android (automático pelo geolocator) |

## Diferenças da versão Swift

| Aspecto | Swift (original) | Flutter |
|---|---|---|
| Plataforma | iOS only | iOS + Android |
| Persistência | CoreData | SQLite (sqflite) |
| Mapas | MapKit | flutter_map (OSM) |
| CarPlay | CarPlay framework nativo | flutter_carplay |
| Estado | Combine + @Published | provider + ChangeNotifier |
