// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enums.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

const _$UserRoleEnumMap = {
  UserRole.admin: 'ADMIN',
  UserRole.manager: 'MANAGER',
  UserRole.operator: 'OPERATOR',
  UserRole.sales: 'SALES',
};

const _$UserStatusEnumMap = {
  UserStatus.active: 'ACTIVE',
  UserStatus.inActive: 'INACTIVE',
  UserStatus.suspended: 'SUSPENDED',
};

const _$SubscriptionStatusEnumMap = {
  SubscriptionStatus.pending: 'PENDING',
  SubscriptionStatus.trial: 'TRIAL',
  SubscriptionStatus.active: 'ACTIVE',
  SubscriptionStatus.pastDue: 'PAST_DUE',
  SubscriptionStatus.suspended: 'SUSPENDED',
  SubscriptionStatus.cancelled: 'CANCELLED',
  SubscriptionStatus.expired: 'EXPIRED',
};

const _$BillingCycleEnumMap = {
  BillingCycle.monthly: 'MONTHLY',
  BillingCycle.yearly: 'YEARLY',
};

const _$SubscriptionPricingTypeEnumMap = {
  SubscriptionPricingType.standard: 'STANDARD',
  SubscriptionPricingType.custom: 'CUSTOM',
};

const _$SubscriptionSupplyTypeEnumMap = {
  SubscriptionSupplyType.intraState: 'INTRA_STATE',
  SubscriptionSupplyType.interState: 'INTER_STATE',
  SubscriptionSupplyType.zeroRated: 'ZERO_RATED',
};

const _$TaxRegistrationStatusEnumMap = {
  TaxRegistrationStatus.registered: 'REGISTERED',
  TaxRegistrationStatus.unregistered: 'UNREGISTERED',
};

const _$SubscriptionPaymentStatusEnumMap = {
  SubscriptionPaymentStatus.pending: 'PENDING',
  SubscriptionPaymentStatus.verified: 'VERIFIED',
  SubscriptionPaymentStatus.rejected: 'REJECTED',
  SubscriptionPaymentStatus.refunded: 'REFUNDED',
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.upi: 'UPI',
  PaymentMethod.bankTransfer: 'BANK_TRANSFER',
  PaymentMethod.cash: 'CASH',
  PaymentMethod.cheque: 'CHEQUE',
  PaymentMethod.other: 'OTHER',
};

const _$CustomerStatusEnumMap = {
  CustomerStatus.active: 'ACTIVE',
  CustomerStatus.inActive: 'INACTIVE',
};

const _$OrderStatusEnumMap = {
  OrderStatus.draft: 'DRAFT',
  OrderStatus.approved: 'APPROVED',
  OrderStatus.inProduction: 'IN_PRODUCTION',
  OrderStatus.completed: 'COMPLETED',
  OrderStatus.shipped: 'SHIPPED',
  OrderStatus.delivered: 'DELIVERED',
  OrderStatus.cancelled: 'CANCELLED',
};

const _$ProjectStatusEnumMap = {
  ProjectStatus.planning: 'PLANNING',
  ProjectStatus.inProgress: 'IN_PROGRESS',
  ProjectStatus.onHold: 'ON_HOLD',
  ProjectStatus.completed: 'COMPLETED',
  ProjectStatus.cancelled: 'CANCELLED',
  ProjectStatus.unknown: 'UNKNOWN',
};

const _$ProductionStatusEnumMap = {
  ProductionStatus.pending: 'PENDING',
  ProductionStatus.inProgress: 'IN_PROGRESS',
  ProductionStatus.done: 'DONE',
  ProductionStatus.rejected: 'REJECTED',
  ProductionStatus.unknown: 'UNKNOWN',
};

const _$SheetTypeEnumMap = {
  SheetType.full: 'FULL',
  SheetType.offcut: 'OFFCUT',
  SheetType.unknown: 'UNKNOWN',
};

const _$SheetStatusEnumMap = {
  SheetStatus.available: 'AVAILABLE',
  SheetStatus.reserved: 'RESERVED',
  SheetStatus.inProduction: 'IN_PRODUCTION',
  SheetStatus.used: 'USED',
  SheetStatus.scraped: 'SCRAPPED',
  SheetStatus.unknown: 'UNKNOWN',
};

const _$HardwareTypeEnumMap = {
  HardwareType.drawerSystem: 'DRAWER_SYSTEM',
  HardwareType.slidingSystem: 'SLIDING_SYSTEM',
  HardwareType.leg: 'LEG',
  HardwareType.bracket: 'BRACKET',
  HardwareType.edgeBand: 'EDGE_BAND',
  HardwareType.adhesive: 'ADHESIVE',
  HardwareType.fastener: 'FASTENER',
  HardwareType.accessory: 'ACCESSORY',
  HardwareType.hinge: 'HINGE',
  HardwareType.handle: 'HANDLE',
  HardwareType.channel: 'CHANNEL',
  HardwareType.lock: 'LOCK',
  HardwareType.screw: 'SCREW',
  HardwareType.connector: 'CONNECTOR',
  HardwareType.gasSpring: 'GAS_SPRING',
  HardwareType.other: 'OTHER',
};

const _$HardwareUnitEnumMap = {
  HardwareUnit.pcs: 'PCS',
  HardwareUnit.box: 'BOX',
  HardwareUnit.pack: 'PACK',
  HardwareUnit.set: 'SET',
  HardwareUnit.pair: 'PAIR',
  HardwareUnit.meter: 'METER',
  HardwareUnit.kg: 'KG',
};

const _$InventoryStatusEnumMap = {
  InventoryStatus.available: 'AVAILABLE',
  InventoryStatus.reserved: 'RESERVED',
  InventoryStatus.used: 'USED',
  InventoryStatus.scrap: 'SCRAP',
};

const _$StockMovementTypeEnumMap = {
  StockMovementType.inStock: 'ADMIN',
  StockMovementType.out: 'OUT',
  StockMovementType.reserve: 'ADJUSTMENT',
  StockMovementType.release: 'RELEASE',
  StockMovementType.adjustment: 'ADJUSTMENT',
  StockMovementType.unknown: 'UNKNOWN',
};

const _$ShipmentStatusEnumMap = {
  ShipmentStatus.pending: 'PENDING',
  ShipmentStatus.dispatched: 'DISPATCHED',
  ShipmentStatus.inTransit: 'IN_TRANSIT',
  ShipmentStatus.delivered: 'DELIVERED',
  ShipmentStatus.cancelled: 'CANCELLED',
  ShipmentStatus.unknown: 'UNKNOWN',
};

const _$DriverStatusEnumMap = {
  DriverStatus.active: 'ADMIN',
  DriverStatus.inactive: 'INACTIVE',
  DriverStatus.onLeave: 'ON_LEAVE',
  DriverStatus.unknown: 'UNKNOWN',
};

const _$BoardStatusEnumMap = {
  BoardStatus.pending: 'ADMIN',
  BoardStatus.cutting: 'IN_CUTTING',
  BoardStatus.cutDone: 'CUT_DONE',
  BoardStatus.cancelled: 'CANCELLED',
  BoardStatus.unknown: 'UNKNOWN',
};

const _$AllocationStrategyEnumMap = {
  AllocationStrategy.auto: 'ADMIN',
  AllocationStrategy.offcutOnly: 'OFFCUT_ONLY',
  AllocationStrategy.fullSheetOnly: 'FULL_SHEET_ONLY',
  AllocationStrategy.offcutPriority: 'MIN_WASTE',
  AllocationStrategy.minWaste: 'MIN_WASTE',
  AllocationStrategy.unknown: 'UNKNOWN',
};

const _$PackageStatusEnumMap = {
  PackageStatus.packing: 'ADMIN',
  PackageStatus.packed: 'PACKED',
  PackageStatus.loaded: 'LOADED',
  PackageStatus.unknown: 'UNKNOWN',
};

const _$PackingStatusEnumMap = {
  PackingStatus.notPacked: 'ADMIN',
  PackingStatus.packed: 'PACKED',
  PackingStatus.shipped: 'SHIPPED',
  PackingStatus.unknown: 'UNKNOWN',
};

const _$InventoryTypeEnumMap = {
  InventoryType.sheet: 'SHEET',
  InventoryType.hardware: 'HARDWARE',
  InventoryType.offcut: 'OFFCUT',
  InventoryType.finishedGood: 'FINISHED_GOOD',
  InventoryType.unknown: 'UNKNOWN',
};

const _$MaterialTypeEnumMap = {
  MaterialType.mdf: 'MDF',
  MaterialType.hdhmr: 'HDHMR',
  MaterialType.plywood: 'PLYWOOD',
  MaterialType.particleBoard: 'PARTICLE_BOARD',
  MaterialType.laminate: 'LAMINATE',
  MaterialType.acrylic: 'ACRYLIC',
  MaterialType.aluminium: 'ALUMINIUM',
  MaterialType.other: 'OTHER',
  MaterialType.consumable: 'CONSUMABLE',
  MaterialType.unknown: 'UNKNOWN',
};

const _$PieceStatusEnumMap = {
  PieceStatus.pending: 'PENDING',
  PieceStatus.inProgress: 'IN_PROGRESS',
  PieceStatus.failed: 'FAILED',
  PieceStatus.completed: 'COMPLETED',
};

const _$WarehouseStatusEnumMap = {
  WarehouseStatus.active: 'ACTIVE',
  WarehouseStatus.inActive: 'INACTIVE',
  WarehouseStatus.underMaintenance: 'UNDER_MAINTENANCE',
};

const _$OptimizationStatusEnumMap = {
  OptimizationStatus.draft: 'DRAFT',
  OptimizationStatus.inProgress: 'IN_PROGRESS',
  OptimizationStatus.completed: 'COMPLETED',
  OptimizationStatus.cancelled: 'CANCELLED',
  OptimizationStatus.unknown: 'UNKNOWN',
};

const _$MaterialGroupStatusEnumMap = {
  MaterialGroupStatus.ready: 'READY',
  MaterialGroupStatus.optimizing: 'OPTIMIZING',
  MaterialGroupStatus.completed: 'COMPLETED',
  MaterialGroupStatus.failed: 'FAILED',
  MaterialGroupStatus.unknown: 'UNKNOWN',
};

const _$LayoutStatusEnumMap = {
  LayoutStatus.generated: 'GENERATED',
  LayoutStatus.selected: 'SELECTED',
  LayoutStatus.inProduction: 'IN_PRODUCTION',
  LayoutStatus.completed: 'COMPLETED',
  LayoutStatus.cancelled: 'CANCELLED',
  LayoutStatus.unknown: 'UNKNOWN',
};

const _$GrainDirectionEnumMap = {
  GrainDirection.length: 'LENGTH',
  GrainDirection.width: 'WIDTH',
  GrainDirection.none: 'NONE',
};

const _$ProcessStatusEnumMap = {
  ProcessStatus.pending: 'PENDING',
  ProcessStatus.inProgress: 'IN_PROGRESS',
  ProcessStatus.completed: 'COMPLETED',
  ProcessStatus.failed: 'FAILED',
};

const _$RemainingAreaStatusEnumMap = {
  RemainingAreaStatus.pending: 'PENDING',
  RemainingAreaStatus.offcut: 'OFFCUT',
  RemainingAreaStatus.scrap: 'SCRAP',
};

const _$ItemStatusEnumMap = {
  ItemStatus.pending: 'PENDING',
  ItemStatus.inProgress: 'IN_PROGRESS',
  ItemStatus.completed: 'COMPLETED',
  ItemStatus.unknown: 'UNKNOWN',
};
