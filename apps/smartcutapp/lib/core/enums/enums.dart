import 'package:freezed_annotation/freezed_annotation.dart';

enum UserRole {
  @JsonValue('ADMIN')
  admin,
  @JsonValue('MANAGER')
  manager,
  @JsonValue('OPERATOR')
  operator,
  @JsonValue('SALES')
  sales,
}

enum UserStatus {
  @JsonValue('ACTIVE')
  active,
  @JsonValue('INACTIVE')
  inActive,
  @JsonValue('SUSPENDED')
  suspended,
}

enum SubscriptionStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('TRIAL')
  trial,
  @JsonValue('ACTIVE')
  active,
  @JsonValue('PAST_DUE')
  pastDue,
  @JsonValue('SUSPENDED')
  suspended,
  @JsonValue('CANCELLED')
  cancelled,
  @JsonValue('EXPIRED')
  expired,
}

extension SubscriptionStatusLabel on SubscriptionStatus {
  String get label => switch (this) {
    SubscriptionStatus.pending => 'PENDING',
    SubscriptionStatus.trial => 'TRIAL',
    SubscriptionStatus.active => 'ACTIVE',
    SubscriptionStatus.pastDue => 'PAST DUE',
    SubscriptionStatus.suspended => 'SUSPENDED',
    SubscriptionStatus.cancelled => 'CANCELLED',
    SubscriptionStatus.expired => 'EXPIRED',
  };
}

enum BillingCycle {
  @JsonValue('MONTHLY')
  monthly,
  @JsonValue('YEARLY')
  yearly,
}

extension BillingCycleOption on BillingCycle {
  String get apiValue => switch (this) {
    BillingCycle.monthly => 'MONTHLY',
    BillingCycle.yearly => 'YEARLY',
  };

  String get label => switch (this) {
    BillingCycle.monthly => 'Monthly',
    BillingCycle.yearly => 'Yearly',
  };
}

enum SubscriptionPricingType {
  @JsonValue('STANDARD')
  standard,
  @JsonValue('CUSTOM')
  custom,
}

extension SubscriptionPricingTypeOption on SubscriptionPricingType {
  String get apiValue => switch (this) {
    SubscriptionPricingType.standard => 'STANDARD',
    SubscriptionPricingType.custom => 'CUSTOM',
  };

  String get label => switch (this) {
    SubscriptionPricingType.standard => 'Standard',
    SubscriptionPricingType.custom => 'Custom',
  };
}

enum SubscriptionSupplyType {
  @JsonValue('INTRA_STATE')
  intraState,
  @JsonValue('INTER_STATE')
  interState,
  @JsonValue('ZERO_RATED')
  zeroRated,
}

extension SubscriptionSupplyTypeOption on SubscriptionSupplyType {
  String get apiValue => switch (this) {
    SubscriptionSupplyType.intraState => 'INTRA_STATE',
    SubscriptionSupplyType.interState => 'INTER_STATE',
    SubscriptionSupplyType.zeroRated => 'ZERO_RATED',
  };

  String get label => switch (this) {
    SubscriptionSupplyType.intraState => 'Intra state',
    SubscriptionSupplyType.interState => 'Inter state',
    SubscriptionSupplyType.zeroRated => 'Zero rated',
  };
}

enum TaxRegistrationStatus {
  @JsonValue('REGISTERED')
  registered,
  @JsonValue('UNREGISTERED')
  unregistered,
}

extension TaxRegistrationStatusOption on TaxRegistrationStatus {
  String get apiValue => switch (this) {
    TaxRegistrationStatus.registered => 'REGISTERED',
    TaxRegistrationStatus.unregistered => 'UNREGISTERED',
  };

  String get label => switch (this) {
    TaxRegistrationStatus.registered => 'Registered',
    TaxRegistrationStatus.unregistered => 'Unregistered',
  };
}

enum SubscriptionPaymentStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('VERIFIED')
  verified,
  @JsonValue('REJECTED')
  rejected,
  @JsonValue('REFUNDED')
  refunded,
}

extension SubscriptionPaymentStatusLabel on SubscriptionPaymentStatus {
  String get label => name.toUpperCase();
}

enum PaymentMethod {
  @JsonValue('UPI')
  upi,
  @JsonValue('BANK_TRANSFER')
  bankTransfer,
  @JsonValue('CASH')
  cash,
  @JsonValue('CHEQUE')
  cheque,
  @JsonValue('OTHER')
  other,
}

extension PaymentMethodLabel on PaymentMethod {
  String get apiValue => switch (this) {
    PaymentMethod.upi => 'UPI',
    PaymentMethod.bankTransfer => 'BANK_TRANSFER',
    PaymentMethod.cash => 'CASH',
    PaymentMethod.cheque => 'CHEQUE',
    PaymentMethod.other => 'OTHER',
  };

  String get label => switch (this) {
    PaymentMethod.upi => 'UPI',
    PaymentMethod.bankTransfer => 'BANK TRANSFER',
    PaymentMethod.cash => 'CASH',
    PaymentMethod.cheque => 'CHEQUE',
    PaymentMethod.other => 'OTHER',
  };
}

enum CustomerStatus {
  @JsonValue('ACTIVE')
  active,
  @JsonValue('INACTIVE')
  inActive,
}

enum OrderStatus {
  @JsonValue('DRAFT')
  draft,
  @JsonValue('APPROVED')
  approved,
  @JsonValue('IN_PRODUCTION')
  inProduction,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('SHIPPED')
  shipped,
  @JsonValue('DELIVERED')
  delivered,
  @JsonValue('CANCELLED')
  cancelled,
}

enum ProjectStatus {
  @JsonValue('PLANNING')
  planning,
  @JsonValue('IN_PROGRESS')
  inProgress,
  @JsonValue('ON_HOLD')
  onHold,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('CANCELLED')
  cancelled,
  @JsonValue('UNKNOWN')
  unknown,
}

enum ProductionStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('IN_PROGRESS')
  inProgress,
  @JsonValue('DONE')
  done,
  @JsonValue('REJECTED')
  rejected,
  @JsonValue('UNKNOWN')
  unknown,
}

enum SheetType {
  @JsonValue('FULL')
  full,
  @JsonValue('OFFCUT')
  offcut,
  @JsonValue('UNKNOWN')
  unknown,
}

enum SheetStatus {
  @JsonValue('AVAILABLE')
  available,
  @JsonValue('RESERVED')
  reserved,
  @JsonValue('IN_PRODUCTION')
  inProduction,
  @JsonValue('USED')
  used,
  @JsonValue('SCRAPPED')
  scraped,
  @JsonValue('UNKNOWN')
  unknown,
}

enum HardwareType {
  @JsonValue('DRAWER_SYSTEM')
  drawerSystem,
  @JsonValue('SLIDING_SYSTEM')
  slidingSystem,
  @JsonValue('LEG')
  leg,
  @JsonValue('BRACKET')
  bracket,
  @JsonValue('EDGE_BAND')
  edgeBand,
  @JsonValue('ADHESIVE')
  adhesive,
  @JsonValue('FASTENER')
  fastener,
  @JsonValue('ACCESSORY')
  accessory,

  @JsonValue('HINGE')
  hinge,
  @JsonValue('HANDLE')
  handle,
  @JsonValue('CHANNEL')
  channel,
  @JsonValue('LOCK')
  lock,
  @JsonValue('SCREW')
  screw,
  @JsonValue('CONNECTOR')
  connector,
  @JsonValue('GAS_SPRING')
  gasSpring,
  @JsonValue('OTHER')
  other,
}

enum HardwareUnit {
  @JsonValue('PCS')
  pcs,
  @JsonValue('BOX')
  box,
  @JsonValue('PACK')
  pack,
  @JsonValue('SET')
  set,
  @JsonValue('PAIR')
  pair,
  @JsonValue('METER')
  meter,
  @JsonValue('KG')
  kg,
}

enum MachineType {
  @JsonValue('CNC')
  cnc,
  @JsonValue('PANEL_SAW')
  panelSaw,
  @JsonValue('EDGE_BANDER')
  edgeBander,
  @JsonValue('DRILLING')
  drilling,
  @JsonValue('OTHER')
  other,
}

enum InventoryStatus {
  @JsonValue('AVAILABLE')
  available,
  @JsonValue('RESERVED')
  reserved,
  @JsonValue('USED')
  used,
  @JsonValue('SCRAP')
  scrap,
}

enum StockMovementType {
  @JsonValue('ADMIN')
  inStock,
  @JsonValue('OUT')
  out,
  @JsonValue('ADJUSTMENT')
  reserve,
  @JsonValue('RELEASE')
  release,
  @JsonValue('ADJUSTMENT')
  adjustment,
  @JsonValue('UNKNOWN')
  unknown,
}

enum ShipmentStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('DISPATCHED')
  dispatched,
  @JsonValue('IN_TRANSIT')
  inTransit,
  @JsonValue('DELIVERED')
  delivered,
  @JsonValue('CANCELLED')
  cancelled,
  @JsonValue('UNKNOWN')
  unknown,
}

enum DriverStatus {
  @JsonValue('ADMIN')
  active,
  @JsonValue('INACTIVE')
  inactive,
  @JsonValue('ON_LEAVE')
  onLeave,
  @JsonValue('UNKNOWN')
  unknown,
}

enum BoardStatus {
  @JsonValue('ADMIN')
  pending,
  @JsonValue('IN_CUTTING')
  cutting,
  @JsonValue('CUT_DONE')
  cutDone,
  @JsonValue('CANCELLED')
  cancelled,
  @JsonValue('UNKNOWN')
  unknown,
}

enum AllocationStrategy {
  @JsonValue('ADMIN')
  auto,
  @JsonValue('OFFCUT_ONLY')
  offcutOnly,
  @JsonValue('FULL_SHEET_ONLY')
  fullSheetOnly,
  @JsonValue('MIN_WASTE')
  offcutPriority,
  @JsonValue('MIN_WASTE')
  minWaste,
  @JsonValue('UNKNOWN')
  unknown,
}

enum PackageStatus {
  @JsonValue('ADMIN')
  packing,
  @JsonValue('PACKED')
  packed,
  @JsonValue('LOADED')
  loaded,
  @JsonValue('UNKNOWN')
  unknown,
}

enum PackingStatus {
  @JsonValue('ADMIN')
  notPacked,
  @JsonValue('PACKED')
  packed,
  @JsonValue('SHIPPED')
  shipped,
  @JsonValue('UNKNOWN')
  unknown,
}

enum InventoryType {
  @JsonValue('SHEET')
  sheet,
  @JsonValue('HARDWARE')
  hardware,
  @JsonValue('OFFCUT')
  offcut,
  @JsonValue('FINISHED_GOOD')
  finishedGood,
  @JsonValue('UNKNOWN')
  unknown,
}

enum MaterialType {
  @JsonValue('MDF')
  mdf,
  @JsonValue('HDHMR')
  hdhmr,
  @JsonValue('PLYWOOD')
  plywood,
  @JsonValue('PARTICLE_BOARD')
  particleBoard,
  @JsonValue('LAMINATE')
  laminate,
  @JsonValue('ACRYLIC')
  acrylic,
  @JsonValue('ALUMINIUM')
  aluminium,
  @JsonValue('OTHER')
  other,
  @JsonValue('CONSUMABLE')
  consumable,
  @JsonValue('UNKNOWN')
  unknown,
}

enum ScreenType { mobile, tablet, desktop }

enum PieceStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('IN_PROGRESS')
  inProgress,
  @JsonValue('FAILED')
  failed,
  @JsonValue('COMPLETED')
  completed,
}

enum WarehouseStatus {
  @JsonValue('ACTIVE')
  active,
  @JsonValue('INACTIVE')
  inActive,
  @JsonValue('UNDER_MAINTENANCE')
  underMaintenance,
}

enum OptimizationStatus {
  @JsonValue('DRAFT')
  draft,
  @JsonValue('IN_PROGRESS')
  inProgress,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('CANCELLED')
  cancelled,
  @JsonValue('UNKNOWN')
  unknown,
}

enum MaterialGroupStatus {
  @JsonValue('READY')
  ready,
  @JsonValue('OPTIMIZING')
  optimizing,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('FAILED')
  failed,
  @JsonValue('UNKNOWN')
  unknown,
}

enum LayoutStatus {
  @JsonValue('GENERATED')
  generated,
  @JsonValue('SELECTED')
  selected,
  @JsonValue('IN_PRODUCTION')
  inProduction,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('CANCELLED')
  cancelled,
  @JsonValue('UNKNOWN')
  unknown,
}

enum GrainDirection {
  @JsonValue('LENGTH')
  length,
  @JsonValue('WIDTH')
  width,
  @JsonValue('NONE')
  none,
}

extension GrainDirectionLabel on GrainDirection {
  String get label => switch (this) {
    GrainDirection.length => 'Length',
    GrainDirection.width => 'Width',
    GrainDirection.none => 'None',
  };
}

enum ProcessStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('IN_PROGRESS')
  inProgress,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('FAILED')
  failed,
}

enum RemainingAreaStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('OFFCUT')
  offcut,
  @JsonValue('SCRAP')
  scrap,
}

enum ItemStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('IN_PROGRESS')
  inProgress,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('UNKNOWN')
  unknown,
}
