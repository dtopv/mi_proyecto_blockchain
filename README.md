# mi_proyecto_blockchain - P2P Blockchain Finance App
Una plataforma de finanzas descentralizada (DeFi)
desarrollada en Flutter que permite realizar
transferencias de activos y gestionar un mercado de
préstamos de forma totalmente offline. El sistema utiliza 
una arquitectura de red en malla (Mesh Network) y tecnología 
Blockchain propia para garantizar la integridad y 
transparencia de los datos sin depender de servidores 
centrales ni conexión a internet.

## Características Principales
- Red P2P Autónoma: Conexión automática entre dispositivos cercanos mediante Bluetooth y Wi-Fi Direct utilizando la API Google Nearby Connections.
- Blockchain Distribuida: Implementación de una cadena de bloques con validación de hashes SHA-256 para asegurar la inmutabilidad de las transacciones.
- Actualizaciones en Tiempo Real: Interfaz reactiva basada en Isar Streams que refleja cambios de saldo y nuevas solicitudes de red instantáneamente sin refrescar.
- Mercado de Préstamos Descentralizado: Sistema de solicitudes de crédito visibles para todos los nodos de la red para su aprobación comunitaria (Lending P2P).
- Consenso de Red (Gossip Protocol): Implementación de reenvío automático de datos entre nodos y regla de "la cadena más larga" para resolución de conflictos de historial.
- Interfaz Minimalista: Diseño moderno basado en una paleta de colores Turquesa/Negro/Blanco, optimizado para la legibilidad y rapidez de uso.

## Stack Tecnológico
- Framework: Flutter
- Base de Datos: Isar DB (Motor NoSQL de alto rendimiento con persistencia local).
- Comunicación Offline: Nearby Connections (Estrategia P2P_CLUSTER).
- Criptografía: Crypto (SHA-256).
- Identificación: UUID v4 para identificadores universales.

## Estructura del Proyecto

lib/ <br>
├── data/ <br>
│   ├── datasources/local/  # Configuración y métodos de Isar DB. <br>
│   └── models/             # Esquemas: User, Block, Transaction, LoanRequest. <br>
├── services/               # Lógica de Negocio (Cerebro de la App). <br>
│   ├── nearby_service.dart     # Gestión de red mesh y protocolos de reenvío. <br>
│   ├── blockchain_service.dart # Validación de hashes y creación de bloques. <br>
│   ├── sync_service.dart       # Serialización JSON y reglas de consenso.<br>
│   ├── auth_service.dart       # Gestión de sesión reactiva y Streams.<br>
│   └── transaction_service.dart# Lógica de transferencias y balances.<br>
├── ui/                     # Capa de Presentación.<br>
│   ├── screens/            # Vistas (Dashboard, Transfer, Loans, etc.).<br>
│   └── widgets/            # Componentes UI reutilizables (ActionButton).<br>
└── main.dart               # Punto de entrada y bloque génesis.

## Lógica de la Blockchain

Cada nodo (celular) mantiene su propia copia de la contabilidad. Para garantizar la seguridad:
1. Bloque Génesis: Al iniciar, la app crea el primer bloque inmutable.
2. Encadenamiento: Cada nuevo bloque contiene el hash del bloque anterior. Si un solo byte de una transacción es alterado, la cadena se rompe y el nodo es rechazado por la red.
3. Regla de Consenso: Cuando dos nodos se encuentran, comparan sus longitudes de cadena. El nodo con la cadena más corta asume que el otro tiene la "verdad" más actualizada y sincroniza automáticamente sus datos.

## Instalación y Configuración 
### Requisitos previos
- Flutter SDK (^3.7.2)
- Android SDK 34 (Android 14+)
- Android NDK (27.0.12077973)
### Pasos
1. Instalar dependencias:     flutter pub get
2. Generar código de base de datos:     dart run build_runner build --delete-conflicting-outputs
3. Permisos en el dispositivo:
   Habilitar Bluetooth, GPS y Wi-Fi y Aceptar los permisos de "Dispositivos cercanos" al iniciar la red.

## Guia de Uso

1. Acceso: Regístrate en dos o más dispositivos. Cada cuenta inicia con 100 créditos de cortesía.
2. Sincronización: Abre la pantalla "Red y Usuarios" en ambos teléfonos. Se detectarán y conectarán en malla automáticamente.
3. Transferencia: Ve a "Transfer Assets". Toca el nombre de un usuario cercano detectado, ingresa el monto y confirma.
4. Préstamos: Publica una deuda en "Loan Marketplace". Los demás usuarios verán la solicitud y podrán fondearla con su propio balance.
5. Auditoría: Entra en "Blockchain Explorer" para ver los registros técnicos (Hashes y Marcas de tiempo) de cada movimiento.