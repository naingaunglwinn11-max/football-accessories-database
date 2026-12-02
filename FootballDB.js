// =====================================
// 0. Switch to DB & Clean Up
// =====================================





// =====================================
// 1. Insert Users (9 customers, 3 staff)
// =====================================
db.users.insertMany([
  { _id: 1, full_name: "Demo User 01", email: "user01@example.invalid", phone: "202-555-0101", role: "CUSTOMER", loyalty_points: 100, membership_level: "Gold" },
  { _id: 2, full_name: "Demo User 02", email: "user02@example.invalid", phone: "202-555-0102", role: "CUSTOMER", loyalty_points: 50, membership_level: "Silver" },
  { _id: 3, full_name: "Demo User 03", email: "user03@example.invalid", phone: "202-555-0103", role: "CUSTOMER", loyalty_points: 80, membership_level: "Gold" },
  { _id: 4, full_name: "Demo User 04", email: "user04@example.invalid", phone: "202-555-0104", role: "CUSTOMER", loyalty_points: 70, membership_level: "Silver" },
  { _id: 5, full_name: "Demo User 05", email: "user05@example.invalid", phone: "202-555-0105", role: "CUSTOMER", loyalty_points: 60, membership_level: "Bronze" },
  { _id: 6, full_name: "Demo User 06", email: "user06@example.invalid", phone: "202-555-0106", role: "CUSTOMER", loyalty_points: 200, membership_level: "Platinum" },
  { _id: 7, full_name: "Demo User 07", email: "user07@example.invalid", phone: "202-555-0107", role: "CUSTOMER", loyalty_points: 250, membership_level: "Platinum" },
  { _id: 8, full_name: "Demo User 08", email: "user08@example.invalid", phone: "202-555-0108", role: "CUSTOMER", loyalty_points: 180, membership_level: "Gold" },
  { _id: 9, full_name: "Demo User 09", email: "user09@example.invalid", phone: "202-555-0109", role: "CUSTOMER", loyalty_points: 120, membership_level: "Gold" },
  { _id: 10, full_name: "Demo User 10", email: "user10@example.invalid", phone: "202-555-0110", role: "STAFF", staff_role: "STAFF", salary: 1200 },
  { _id: 11, full_name: "Demo User 11", email: "user11@example.invalid", phone: "202-555-0111", role: "STAFF", staff_role: "STAFF", salary: 1100 },
  { _id: 12, full_name: "Demo User 12", email: "user12@example.invalid", phone: "202-555-0112", role: "STAFF", staff_role: "STAFF", salary: 1000 }
]);

// =====================================
// 2. Insert Suppliers
// =====================================
db.suppliers.insertMany([
  { _id: 1, name: "Demo Supplier 1", contact_info: "supplier1@example.invalid" },
  { _id: 2, name: "Demo Supplier 2", contact_info: "supplier2@example.invalid" },
  { _id: 3, name: "Demo Supplier 3", contact_info: "supplier3@example.invalid" },
  { _id: 4, name: "Demo Supplier 4", contact_info: "supplier4@example.invalid" },
  { _id: 5, name: "Demo Supplier 5", contact_info: "supplier5@example.invalid" }
]);

// =====================================
// 3. Insert Products (10 total)
// =====================================
db.products.insertMany([
  { _id: 1, name: "Predator Boots", brand: "Adidas", price: 180, description: "Firm ground boots", sizes: ["40","41","42"], colors: ["black","red"], supplier_id: 1 },
  { _id: 2, name: "Home Jersey", brand: "Nike", price: 80, description: "Club Jersey", sizes: ["S","M","L"], colors: ["blue","white"], supplier_id: 2 },
  { _id: 3, name: "Goalkeeper Gloves", brand: "Puma", price: 55, description: "Grip gloves", sizes: ["M","L"], colors: ["yellow","black"], supplier_id: 3 },
  { _id: 4, name: "Training Shorts", brand: "Umbro", price: 45, description: "Breathable shorts", sizes: ["S","M","L","XL"], colors: ["black","white"], supplier_id: 5 },
  { _id: 5, name: "Women Fit Jersey", brand: "Nike", price: 70, description: "Slim-fit jersey", sizes: ["S","M","L"], colors: ["pink","white"], supplier_id: 2 },
  { _id: 6, name: "FIFA Pro Ball", brand: "Adidas", price: 120, description: "Match ball size 5", sizes: ["5"], colors: ["white","black"], supplier_id: 1 },
  { _id: 7, name: "Training Cones (20 pcs)", brand: "Nike", price: 25, description: "Agility cones", sizes: ["STD"], colors: ["orange"], supplier_id: 2 },
  { _id: 8, name: "Shin Guards", brand: "Decathlon", price: 35, description: "Protective shin guards", sizes: ["M","L"], colors: ["black"], supplier_id: 4 },
  { _id: 9, name: "Agility Ladder", brand: "Puma", price: 40, description: "Speed training ladder", sizes: ["STD"], colors: ["yellow"], supplier_id: 3 },
  { _id: 10, name: "Whistle", brand: "Decathlon", price: 10, description: "Coach whistle", sizes: ["STD"], colors: ["silver"], supplier_id: 4 }
]);

// =====================================
// 4. Insert Orders with Embedded Items
// =====================================
db.orders.insertMany([
  {
    _id: 101,
    customer_id: 1,
    status: "Pending",
    order_date: new Date(),
    items: [
      { product_id: 1, quantity: 2, unit_price: 180, discount: 0 },
      { product_id: 2, quantity: 1, unit_price: 80, discount: 0.1 }
    ]
  },
  {
    _id: 102,
    customer_id: 2,
    status: "Completed",
    order_date: new Date(),
    items: [
      { product_id: 3, quantity: 1, unit_price: 55, discount: 0 },
      { product_id: 6, quantity: 1, unit_price: 120, discount: 0.05 }
    ]
  },
  {
    _id: 103,
    customer_id: 4,
    status: "Processing",
    order_date: new Date(),
    items: [
      { product_id: 7, quantity: 3, unit_price: 25, discount: 0 },
      { product_id: 8, quantity: 2, unit_price: 35, discount: 0.05 }
    ]
  },
  {
    _id: 104,
    customer_id: 3,
    status: "Completed",
    order_date: new Date(),
    items: [
      { product_id: 9, quantity: 1, unit_price: 40, discount: 0 }
    ]
  },
  {
    _id: 105,
    customer_id: 4,
    status: "Pending",
    order_date: new Date(),
    items: [
      { product_id: 4, quantity: 1, unit_price: 45, discount: 0 },
      { product_id: 5, quantity: 2, unit_price: 70, discount: 0 },
      { product_id: 10, quantity: 2, unit_price: 10, discount: 0 }
    ]
  },
  {
    _id: 106,
    customer_id: 5,
    status: "Completed",
    order_date: new Date(),
    items: [
      { product_id: 7, quantity: 2, unit_price: 25, discount: 0 }
    ]
  }
]);

// =====================================
// 5. Insert Inventory (10 products)
// =====================================
db.inventory.insertMany([
  { product_id: 1, stock_level: 20, reorder_threshold: 5, last_restock: new Date(), managed_by: 10 },
  { product_id: 2, stock_level: 35, reorder_threshold: 5, last_restock: new Date(), managed_by: 11 },
  { product_id: 3, stock_level: 15, reorder_threshold: 5, last_restock: new Date(), managed_by: 12 },
  { product_id: 4, stock_level: 25, reorder_threshold: 5, last_restock: new Date(), managed_by: 10 },
  { product_id: 5, stock_level: 30, reorder_threshold: 5, last_restock: new Date(), managed_by: 11 },
  { product_id: 6, stock_level: 10, reorder_threshold: 5, last_restock: new Date(), managed_by: 12 },
  { product_id: 7, stock_level: 50, reorder_threshold: 5, last_restock: new Date(), managed_by: 10 },
  { product_id: 8, stock_level: 25, reorder_threshold: 5, last_restock: new Date(), managed_by: 11 },
  { product_id: 9, stock_level: 18, reorder_threshold: 5, last_restock: new Date(), managed_by: 12 },
  { product_id: 10, stock_level: 40, reorder_threshold: 5, last_restock: new Date(), managed_by: 10 }
]);

// =====================================
// 6. Indexes + Validation
// =====================================
db.users.createIndex({ email: 1 }, { unique: true });
db.products.createIndex({ brand: 1, name: 1 });
db.orders.createIndex({ customer_id: 1, order_date: -1 });
db.inventory.createIndex({ product_id: 1 }, { unique: true });
