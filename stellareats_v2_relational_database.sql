CREATE TYPE RoleType AS OBJECT (
  roleID      VARCHAR2(10),
  name        VARCHAR2(40),
  description VARCHAR2(100)
);
/

CREATE TYPE EmployeeType AS OBJECT (
  employeeID VARCHAR2(20),
  firstName  VARCHAR2(50),
  surname    VARCHAR2(50),
  email      VARCHAR2(100),
  phone      VARCHAR2(15),
  roleRef    REF RoleType
);
/

CREATE TYPE DeliveryZoneType AS OBJECT (
  zoneID    VARCHAR2(10),
  name      VARCHAR2(30),
  location  VARCHAR2(50)
);
/

CREATE TYPE ZoneManagerType AS OBJECT (
  zoneManagerID VARCHAR2(10),
  employeeRef   REF EmployeeType,
  zoneRef       REF DeliveryZoneType
);
/

CREATE TYPE CustomerType AS OBJECT (
  customerID VARCHAR2(10),
  firstName  VARCHAR2(50),
  surname    VARCHAR2(50),
  email      VARCHAR2(100),
  phone      VARCHAR2(15)
);
/

CREATE TYPE KitchenType;
/

CREATE TYPE MealType AS OBJECT (
  mealID        VARCHAR2(10),
  mealName      VARCHAR2(50),
  calories      NUMBER(5),
  price         NUMBER(6,2),
  dietFriendly  VARCHAR2(30),
  mealType      VARCHAR2(30),
  preparedBy    REF KitchenType
);
/

CREATE TYPE MealRefListType AS TABLE OF REF MealType;
/

CREATE TYPE KitchenType AS OBJECT (
  kitchenID VARCHAR2(10),
  name      VARCHAR2(50),
  meals     MealRefListType
);
/

CREATE TYPE OrderMealType AS OBJECT (
  mealID    VARCHAR2(10),
  quantity  NUMBER(3)
);
/

CREATE TYPE OrderMealListType AS TABLE OF OrderMealType;
/

CREATE TYPE OrderType AS OBJECT (
  orderID      VARCHAR2(10),
  orderDate    DATE,
  orderNote    VARCHAR2(100),
  customerRef  REF CustomerType,
  meals        OrderMealListType
);
/

CREATE TYPE OrderDeliveryType AS OBJECT (
  orderDeliveryID VARCHAR2(10),
  deliveryStatus  VARCHAR2(30),
  orderRef        REF OrderType,
  zoneRef         REF DeliveryZoneType
);
/

CREATE TYPE DroneType AS OBJECT (
  droneID      VARCHAR2(10),
  noFlyZone    VARCHAR2(10),
  narrowStreet VARCHAR2(10)
);
/

CREATE TABLE RoleTable OF RoleType (
  PRIMARY KEY (roleID)
);
/

CREATE TABLE EmployeeTable OF EmployeeType (
  PRIMARY KEY (employeeID),
  SCOPE FOR (roleRef) IS RoleTable
);
/

CREATE TABLE DeliveryZoneTable OF DeliveryZoneType (
  PRIMARY KEY (zoneID)
);
/

CREATE TABLE ZoneManagerTable OF ZoneManagerType (
  PRIMARY KEY (zoneManagerID),
  SCOPE FOR (employeeRef) IS EmployeeTable,
  SCOPE FOR (zoneRef) IS DeliveryZoneTable
);
/

CREATE TABLE CustomerTable OF CustomerType (
  PRIMARY KEY (customerID)
);
/

CREATE TABLE KitchenTable OF KitchenType (
  PRIMARY KEY (kitchenID)
)
NESTED TABLE meals STORE AS KitchenMealsNT;
/

CREATE TABLE MealTable OF MealType (
  PRIMARY KEY (mealID),
  SCOPE FOR (preparedBy) IS KitchenTable
);
/

CREATE TABLE OrderTable OF OrderType (
  PRIMARY KEY (orderID),
  SCOPE FOR (customerRef) IS CustomerTable
)
NESTED TABLE meals STORE AS OrderMealsNT;
/

CREATE TABLE OrderDeliveryTable OF OrderDeliveryType (
  PRIMARY KEY (orderDeliveryID),
  SCOPE FOR (orderRef) IS OrderTable,
  SCOPE FOR (zoneRef) IS DeliveryZoneTable
);
/

CREATE TABLE DroneTable OF DroneType (
  PRIMARY KEY (droneID)
);
/

INSERT INTO RoleTable VALUES (
  RoleType('R005', 'Zone Manager', 'Manages delivery zones')
);

INSERT INTO DeliveryZoneTable VALUES (
  DeliveryZoneType('Z001', 'Newcastle Central', 'Grey Street')
);

INSERT INTO CustomerTable VALUES (
  CustomerType('C001', 'James', 'Clarke', 'james@email.com', '1234567890')
);

INSERT INTO CustomerTable VALUES (
  CustomerType('C002', 'Natasha', 'Bill', 'natasha@email.com', '9876543210')
);

INSERT INTO KitchenTable VALUES (
  KitchenType('K001', 'Bella Cucina', MealRefListType())
);

INSERT INTO MealTable VALUES (
  MealType('M001', 'Truffle Risotto', 600, 12.99, 'Vegetarian', 'Main Course',
    (SELECT REF(k) FROM KitchenTable k WHERE k.kitchenID = 'K001'))
);

INSERT INTO MealTable VALUES (
  MealType('M002', 'Molten Lava Cake', 450, 6.99, 'Gluten-Free', 'Dessert',
    (SELECT REF(k) FROM KitchenTable k WHERE k.kitchenID = 'K001'))
);

INSERT INTO MealTable VALUES (
  MealType('M003', 'Matcha Latte', 150, 4.99, 'Vegan', 'Beverage',
    (SELECT REF(k) FROM KitchenTable k WHERE k.kitchenID = 'K001'))
);

INSERT INTO TABLE (
  SELECT k.meals FROM KitchenTable k WHERE k.kitchenID = 'K001'
) VALUES (
  (SELECT REF(m) FROM MealTable m WHERE m.mealID = 'M001')
);

INSERT INTO TABLE (
  SELECT k.meals FROM KitchenTable k WHERE k.kitchenID = 'K001'
) VALUES (
  (SELECT REF(m) FROM MealTable m WHERE m.mealID = 'M002')
);

INSERT INTO TABLE (
  SELECT k.meals FROM KitchenTable k WHERE k.kitchenID = 'K001'
) VALUES (
  (SELECT REF(m) FROM MealTable m WHERE m.mealID = 'M003')
);

INSERT INTO EmployeeTable VALUES (
  EmployeeType('E001', 'Darren', 'Lo', 'darren@email.com', '1111111111',
    (SELECT REF(r) FROM RoleTable r WHERE r.roleID = 'R005'))
);

INSERT INTO EmployeeTable VALUES (
  EmployeeType('E002', 'Christopher', 'Lambie', 'chris@email.com', '2222222222',
    (SELECT REF(r) FROM RoleTable r WHERE r.roleID = 'R005'))
);

INSERT INTO OrderTable VALUES (
  OrderType('101', DATE '2024-12-05', 'Leave at door',
    (SELECT REF(c) FROM CustomerTable c WHERE c.customerID = 'C001'),
    OrderMealListType(
      OrderMealType('M001', 1),
      OrderMealType('M002', 1)
    )
  )
);

INSERT INTO OrderDeliveryTable VALUES (
  OrderDeliveryType('OD001', 'Delivered',
    (SELECT REF(o) FROM OrderTable o WHERE o.orderID = '101'),
    (SELECT REF(z) FROM DeliveryZoneTable z WHERE z.zoneID = 'Z001')
  )
);

INSERT INTO DroneTable VALUES (
  DroneType('D001', 'Yes', 'No')
);

INSERT INTO ZoneManagerTable VALUES (
  ZoneManagerType('ZM001',
    (SELECT REF(e) FROM EmployeeTable e WHERE e.employeeID = 'E001'),
    (SELECT REF(z) FROM DeliveryZoneTable z WHERE z.zoneID = 'Z001')
  )
);

SELECT
  e.employeeID,
  e.firstName,
  e.surname,
  r.name AS roleName
FROM
  EmployeeTable e
JOIN RoleTable r
  ON e.roleRef = REF(r);

SELECT
  m.mealID,
  m.mealName,
  m.mealType,
  m.dietFriendly,
  m.price,
  DEREF(m.preparedBy).name AS kitchenName
FROM
  MealTable m;


SELECT
  c.firstName AS customerFirstName,
  c.surname   AS customerSurname,
  dz.name     AS zoneName,
  dz.location AS zoneLocation,
  e.firstName AS managerFirstName,
  e.surname   AS managerSurname
FROM
  OrderTable o
JOIN CustomerTable c
  ON o.customerRef = REF(c)
JOIN OrderDeliveryTable od
  ON od.orderRef = REF(o)
JOIN DeliveryZoneTable dz
  ON od.zoneRef = REF(dz)
JOIN ZoneManagerTable zm
  ON zm.zoneRef = REF(dz)
JOIN EmployeeTable e
  ON zm.employeeRef = REF(e);

SELECT
  o.orderID,
  SUM(om.quantity * m.price) AS orderTotalValue
FROM
  OrderTable o,
  TABLE(o.meals) om,
  MealTable m
WHERE
  om.mealID = m.mealID
GROUP BY
  o.orderID;

CREATE INDEX idx_meal_mealtype ON MealTable (mealType);
CREATE INDEX idx_meal_dietfriendly ON MealTable (dietFriendly);
CREATE INDEX idx_zone_name ON DeliveryZoneTable (name);

EXPLAIN PLAN FOR
SELECT
  o.orderID,
  SUM(om.quantity * m.price) AS orderTotalValue
FROM
  OrderTable o,
  TABLE(o.meals) om,
  MealTable m
WHERE
  om.mealID = m.mealID
GROUP BY
  o.orderID;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


