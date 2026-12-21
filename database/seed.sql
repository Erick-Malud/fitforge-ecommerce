-- ============================================================
-- FitForge E-commerce System
-- Sample Data / Database Seed
-- Database: fitforge_db
-- Author: Erick Malud
-- Version: 1.0.0
-- ============================================================

USE fitforge_db;

SET SESSION time_zone = '+00:00';

-- MODULE 1: PRODUCT CATEGORIES


INSERT INTO categories (name, slug, description)
VALUES
    (
        'Equipment',
        'equipment',
        'Gym and home workout equipment.'
    ),
    (
        'Supplements',
        'supplements',
        'Sports nutrition and fitness supplements.'
    ),
    (
        'Sportswear',
        'sportswear',
        'Comfortable clothing for fitness and training.'
    ),
    (
        'Accessories',
        'accessories',
        'Essential accessories for gym and workout sessions.'
    ),
    (
        'Recovery',
        'recovery',
        'Muscle recovery and mobility equipment.'
    ),
    (
        'Bottles & Shakers',
        'bottles-shakers',
        'Water bottles and protein shaker bottles.'
    );


-- MODULE 2: EXERCISE CATEGORIES


INSERT INTO exercise_categories (name, slug, description)
VALUES
    (
        'Chest',
        'chest',
        'Exercises targeting the chest muscles.'
    ),
    (
        'Back',
        'back',
        'Exercises targeting the upper and lower back.'
    ),
    (
        'Shoulders',
        'shoulders',
        'Exercises targeting the shoulder muscles.'
    ),
    (
        'Arms',
        'arms',
        'Exercises targeting the biceps and triceps.'
    ),
    (
        'Legs',
        'legs',
        'Exercises targeting the quadriceps, hamstrings and calves.'
    ),
    (
        'Glutes',
        'glutes',
        'Exercises targeting the gluteal muscles.'
    ),
    (
        'Core',
        'core',
        'Exercises for abdominal and core strength.'
    ),
    (
        'Cardio',
        'cardio',
        'Exercises for cardiovascular endurance.'
    );


-- MODULE 3: PRODUCTS


INSERT INTO products (
    category_id,
    name,
    slug,
    sku,
    description,
    price,
    stock_quantity,
    is_featured
)
VALUES

-- Equipment

(
    (SELECT id FROM categories WHERE slug = 'equipment'),
    'Adjustable Dumbbell',
    'adjustable-dumbbell',
    'FF-EQ-001',
    'Adjustable dumbbell designed for home strength training.',
    89.99, 24, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'equipment'),
    'Resistance Bands Set',
    'resistance-bands-set',
    'FF-EQ-002',
    'A set of resistance bands for versatile workouts.',
    29.99, 40, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'equipment'),
    'Kettlebell 12kg',
    'kettlebell-12kg',
    'FF-EQ-003',
    'Durable kettlebell for strength and functional training.',
    59.99, 18, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'equipment'),
    'Exercise Yoga Mat',
    'exercise-yoga-mat',
    'FF-EQ-004',
    'Non-slip exercise mat for stretching and floor workouts.',
    34.99, 30, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'equipment'),
    'Speed Jump Rope',
    'speed-jump-rope',
    'FF-EQ-005',
    'Adjustable jump rope for cardio training.',
    19.99, 45, FALSE
),

-- Supplements

(
    (SELECT id FROM categories WHERE slug = 'supplements'),
    'Whey Protein 1kg',
    'whey-protein-1kg',
    'FF-SU-001',
    'Whey protein powder in a 1kg package.',
    49.99, 45, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'supplements'),
    'Creatine Monohydrate 300g',
    'creatine-monohydrate-300g',
    'FF-SU-002',
    'Creatine monohydrate powder in a 300g package.',
    34.99, 35, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'supplements'),
    'Pre-Workout Powder',
    'pre-workout-powder',
    'FF-SU-003',
    'Sports nutrition powder for pre-workout use.',
    44.99, 28, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'supplements'),
    'BCAA Powder 250g',
    'bcaa-powder-250g',
    'FF-SU-004',
    'Branched-chain amino acid powder.',
    39.99, 22, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'supplements'),
    'Plant Protein 1kg',
    'plant-protein-1kg',
    'FF-SU-005',
    'Plant-based protein powder in a 1kg package.',
    54.99, 26, FALSE
),

-- Sportswear

(
    (SELECT id FROM categories WHERE slug = 'sportswear'),
    'Training T-Shirt',
    'training-t-shirt',
    'FF-SW-001',
    'Lightweight and breathable training shirt.',
    29.99, 40, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'sportswear'),
    'Gym Shorts',
    'gym-shorts',
    'FF-SW-002',
    'Comfortable shorts designed for gym workouts.',
    34.99, 35, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'sportswear'),
    'Compression Top',
    'compression-top',
    'FF-SW-003',
    'Stretch-fit compression training top.',
    39.99, 25, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'sportswear'),
    'Training Hoodie',
    'training-hoodie',
    'FF-SW-004',
    'Comfortable hoodie for training and casual wear.',
    64.99, 20, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'sportswear'),
    'Training Joggers',
    'training-joggers',
    'FF-SW-005',
    'Flexible joggers for everyday fitness activities.',
    49.99, 27, FALSE
),

-- Accessories

(
    (SELECT id FROM categories WHERE slug = 'accessories'),
    'Training Gloves',
    'training-gloves',
    'FF-AC-001',
    'Padded training gloves for weightlifting.',
    24.99, 18, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'accessories'),
    'Weightlifting Belt',
    'weightlifting-belt',
    'FF-AC-002',
    'Adjustable belt designed for weightlifting.',
    49.99, 15, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'accessories'),
    'Wrist Wraps',
    'wrist-wraps',
    'FF-AC-003',
    'Adjustable wrist wraps for gym training.',
    19.99, 32, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'accessories'),
    'Lifting Straps',
    'lifting-straps',
    'FF-AC-004',
    'Durable straps for pulling exercises.',
    16.99, 38, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'accessories'),
    'Fitness Gym Bag',
    'fitness-gym-bag',
    'FF-AC-005',
    'Spacious gym bag with multiple compartments.',
    59.99, 12, FALSE
),

-- Recovery

(
    (SELECT id FROM categories WHERE slug = 'recovery'),
    'Foam Roller',
    'foam-roller',
    'FF-RC-001',
    'Textured foam roller for mobility and recovery routines.',
    29.99, 25, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'recovery'),
    'Massage Gun',
    'massage-gun',
    'FF-RC-002',
    'Rechargeable handheld massage device.',
    119.99, 10, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'recovery'),
    'Massage Ball',
    'massage-ball',
    'FF-RC-003',
    'Compact massage ball for targeted self-massage.',
    12.99, 40, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'recovery'),
    'Stretching Strap',
    'stretching-strap',
    'FF-RC-004',
    'Multi-loop strap for stretching routines.',
    17.99, 30, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'recovery'),
    'Recovery Roller Stick',
    'recovery-roller-stick',
    'FF-RC-005',
    'Manual roller stick for muscle massage.',
    24.99, 22, FALSE
),

-- Bottles & Shakers

(
    (SELECT id FROM categories WHERE slug = 'bottles-shakers'),
    'Fitness Shaker 700ml',
    'fitness-shaker-700ml',
    'FF-BS-001',
    'Protein shaker bottle with a mixing ball.',
    14.99, 60, TRUE
),
(
    (SELECT id FROM categories WHERE slug = 'bottles-shakers'),
    'Sports Water Bottle 1L',
    'sports-water-bottle-1l',
    'FF-BS-002',
    'Reusable water bottle with a secure lid.',
    19.99, 45, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'bottles-shakers'),
    'Stainless Steel Bottle',
    'stainless-steel-bottle',
    'FF-BS-003',
    'Insulated stainless steel water bottle.',
    34.99, 30, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'bottles-shakers'),
    'Large Water Jug 2L',
    'large-water-jug-2l',
    'FF-BS-004',
    'Large capacity reusable water container.',
    24.99, 20, FALSE
),
(
    (SELECT id FROM categories WHERE slug = 'bottles-shakers'),
    'Electric Protein Shaker',
    'electric-protein-shaker',
    'FF-BS-005',
    'Rechargeable electric mixing bottle.',
    49.99, 4, TRUE
);


-- MODULE 4: PRODUCT IMAGES


INSERT INTO product_images (
    product_id,
    image_url,
    alt_text,
    is_primary,
    sort_order
)
SELECT
    id,
    CONCAT('/uploads/products/', slug, '.webp'),
    name,
    TRUE,
    1
FROM products
WHERE sku IN (
    'FF-EQ-001', 'FF-EQ-002', 'FF-EQ-003',
    'FF-EQ-004', 'FF-EQ-005',

    'FF-SU-001', 'FF-SU-002', 'FF-SU-003',
    'FF-SU-004', 'FF-SU-005',

    'FF-SW-001', 'FF-SW-002', 'FF-SW-003',
    'FF-SW-004', 'FF-SW-005',

    'FF-AC-001', 'FF-AC-002', 'FF-AC-003',
    'FF-AC-004', 'FF-AC-005',

    'FF-RC-001', 'FF-RC-002', 'FF-RC-003',
    'FF-RC-004', 'FF-RC-005',

    'FF-BS-001', 'FF-BS-002', 'FF-BS-003',
    'FF-BS-004', 'FF-BS-005'
);


-- MODULE 5: EXERCISES


INSERT INTO exercises (
    category_id,
    name,
    description,
    instructions,
    difficulty,
    equipment,
    recommended_sets,
    recommended_reps
)
VALUES

-- CHEST

(
    (SELECT id FROM exercise_categories WHERE slug = 'chest'),
    'Bench Press',
    'Compound chest strength exercise.',
    'Lie on the bench, lower the bar toward the chest and press upward with control.',
    'intermediate', 'Barbell and bench', 3, '8-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'chest'),
    'Incline Dumbbell Press',
    'Upper chest strength exercise.',
    'Sit on an incline bench and press the dumbbells upward with control.',
    'intermediate', 'Dumbbells and incline bench', 3, '8-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'chest'),
    'Chest Fly',
    'Chest isolation exercise.',
    'Maintain slightly bent elbows and bring the arms together in a controlled motion.',
    'beginner', 'Chest fly machine', 3, '10-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'chest'),
    'Push Up',
    'Bodyweight chest exercise.',
    'Maintain a straight body position, lower the chest and push upward.',
    'beginner', 'Bodyweight', 3, '10-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'chest'),
    'Cable Crossover',
    'Cable-based chest isolation exercise.',
    'Bring the cable handles together in front of the body with controlled movement.',
    'intermediate', 'Cable machine', 3, '12-15'
),

-- BACK

(
    (SELECT id FROM exercise_categories WHERE slug = 'back'),
    'Lat Pulldown',
    'Upper back pulling exercise.',
    'Pull the bar toward the upper chest and return slowly to the starting position.',
    'beginner', 'Lat pulldown machine', 3, '10-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'back'),
    'Seated Cable Row',
    'Middle back strength exercise.',
    'Pull the cable handle toward the torso while maintaining a neutral spine.',
    'beginner', 'Cable row machine', 3, '10-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'back'),
    'Bent Over Row',
    'Compound back strength exercise.',
    'Hinge at the hips and pull the bar toward the torso while maintaining a neutral spine.',
    'intermediate', 'Barbell', 3, '8-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'back'),
    'Pull Up',
    'Bodyweight upper back exercise.',
    'Hang from the bar and pull the body upward before lowering with control.',
    'advanced', 'Pull-up bar', 3, '6-10'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'back'),
    'Single Arm Dumbbell Row',
    'Unilateral back exercise.',
    'Support the body on a bench and pull the dumbbell toward the hip.',
    'beginner', 'Dumbbell and bench', 3, '10-12'
),

-- SHOULDERS

(
    (SELECT id FROM exercise_categories WHERE slug = 'shoulders'),
    'Shoulder Press',
    'Compound shoulder strength exercise.',
    'Press the dumbbells overhead and lower them slowly to shoulder level.',
    'intermediate', 'Dumbbells', 3, '8-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'shoulders'),
    'Lateral Raise',
    'Side shoulder isolation exercise.',
    'Raise the dumbbells outward to shoulder level without swinging the body.',
    'beginner', 'Dumbbells', 3, '12-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'shoulders'),
    'Front Raise',
    'Front shoulder isolation exercise.',
    'Raise the dumbbells forward to shoulder level and lower with control.',
    'beginner', 'Dumbbells', 3, '10-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'shoulders'),
    'Reverse Fly',
    'Rear shoulder isolation exercise.',
    'Move the arms outward while maintaining controlled shoulder movement.',
    'beginner', 'Reverse fly machine', 3, '12-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'shoulders'),
    'Face Pull',
    'Rear shoulder and upper back exercise.',
    'Pull the rope toward the face while keeping the movement controlled.',
    'intermediate', 'Cable machine and rope', 3, '12-15'
),

-- ARMS

(
    (SELECT id FROM exercise_categories WHERE slug = 'arms'),
    'Biceps Curl',
    'Biceps isolation exercise.',
    'Keep the elbows close to the body and curl the dumbbells upward.',
    'beginner', 'Dumbbells', 3, '10-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'arms'),
    'Hammer Curl',
    'Biceps and forearm exercise.',
    'Curl the dumbbells using a neutral grip and lower them slowly.',
    'beginner', 'Dumbbells', 3, '10-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'arms'),
    'Preacher Curl',
    'Supported biceps isolation exercise.',
    'Rest the upper arms on the pad and curl the weight with control.',
    'beginner', 'Preacher curl bench', 3, '10-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'arms'),
    'Triceps Pushdown',
    'Cable triceps isolation exercise.',
    'Keep the elbows close to the torso and extend the arms downward.',
    'beginner', 'Cable machine', 3, '10-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'arms'),
    'Overhead Triceps Extension',
    'Overhead triceps exercise.',
    'Bend and extend the elbows while maintaining a stable body position.',
    'intermediate', 'Dumbbell', 3, '10-12'
),

-- LEGS

(
    (SELECT id FROM exercise_categories WHERE slug = 'legs'),
    'Back Squat',
    'Compound lower body strength exercise.',
    'Lower into a squat with a stable torso and rise through the feet with control.',
    'intermediate', 'Barbell and squat rack', 3, '8-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'legs'),
    'Leg Press',
    'Machine-based lower body exercise.',
    'Lower the platform within a comfortable range and press upward without locking the knees.',
    'beginner', 'Leg press machine', 3, '10-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'legs'),
    'Leg Extension',
    'Quadriceps isolation exercise.',
    'Extend the knees using a controlled motion and return slowly.',
    'beginner', 'Leg extension machine', 3, '12-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'legs'),
    'Leg Curl',
    'Hamstring isolation exercise.',
    'Bend the knees against resistance and return to the starting position slowly.',
    'beginner', 'Leg curl machine', 3, '12-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'legs'),
    'Calf Raise',
    'Calf muscle isolation exercise.',
    'Raise the heels with control and lower them slowly.',
    'beginner', 'Calf raise machine', 3, '12-15'
),

-- GLUTES

(
    (SELECT id FROM exercise_categories WHERE slug = 'glutes'),
    'Hip Thrust',
    'Glute-focused hip extension exercise.',
    'Drive through the feet and extend the hips without overextending the lower back.',
    'intermediate', 'Barbell and bench', 3, '10-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'glutes'),
    'Glute Kickback',
    'Glute isolation exercise.',
    'Extend one leg backward while keeping the torso stable.',
    'beginner', 'Cable machine', 3, '12-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'glutes'),
    'Bulgarian Split Squat',
    'Unilateral lower body exercise.',
    'Place the rear foot on a bench and lower the body with control.',
    'intermediate', 'Dumbbells and bench', 3, '8-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'glutes'),
    'Glute Bridge',
    'Bodyweight glute extension exercise.',
    'Lie on the floor with bent knees and raise the hips with control.',
    'beginner', 'Exercise mat', 3, '12-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'glutes'),
    'Romanian Deadlift',
    'Posterior chain strength exercise.',
    'Hinge at the hips with slightly bent knees while maintaining a neutral spine.',
    'intermediate', 'Barbell', 3, '8-12'
),

-- CORE

(
    (SELECT id FROM exercise_categories WHERE slug = 'core'),
    'Crunch',
    'Abdominal isolation exercise.',
    'Lift the shoulders slightly from the floor using the abdominal muscles.',
    'beginner', 'Exercise mat', 3, '12-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'core'),
    'Leg Raise',
    'Abdominal strength exercise.',
    'Raise and lower the legs while maintaining a controlled torso position.',
    'intermediate', 'Exercise mat', 3, '10-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'core'),
    'Cable Crunch',
    'Resistance-based abdominal exercise.',
    'Flex the torso against cable resistance using controlled movement.',
    'intermediate', 'Cable machine', 3, '12-15'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'core'),
    'Russian Twist',
    'Rotational core exercise.',
    'Rotate the torso gently from side to side with control.',
    'intermediate', 'Exercise mat', 3, '10-12'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'core'),
    'Dead Bug',
    'Core stability exercise.',
    'Extend opposite arms and legs while maintaining a stable lower back position.',
    'beginner', 'Exercise mat', 3, '10-12'
),

-- CARDIO

(
    (SELECT id FROM exercise_categories WHERE slug = 'cardio'),
    'Treadmill Walking',
    'Walking-based cardiovascular exercise.',
    'Walk at a comfortable pace while maintaining an upright posture.',
    'beginner', 'Treadmill', NULL, '10-20 minutes'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'cardio'),
    'Stationary Cycling',
    'Cycling-based cardiovascular exercise.',
    'Adjust the seat position and pedal at a comfortable resistance.',
    'beginner', 'Stationary bike', NULL, '10-20 minutes'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'cardio'),
    'Elliptical Training',
    'Low-impact cardiovascular exercise.',
    'Move the pedals smoothly while maintaining a stable posture.',
    'beginner', 'Elliptical machine', NULL, '10-20 minutes'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'cardio'),
    'Rowing Machine',
    'Full-body cardiovascular exercise.',
    'Coordinate leg drive, torso movement and arm pulling using controlled technique.',
    'intermediate', 'Rowing machine', NULL, '10-15 minutes'
),
(
    (SELECT id FROM exercise_categories WHERE slug = 'cardio'),
    'Stair Climber',
    'Step-based cardiovascular exercise.',
    'Step at a comfortable pace while maintaining a stable body position.',
    'intermediate', 'Stair climber', NULL, '10-15 minutes'
);


-- MODULE 6: EXERCISE IMAGES


INSERT INTO exercise_images (
    exercise_id,
    image_url,
    alt_text,
    sort_order
)
SELECT
    id,
    CONCAT(
        '/uploads/exercises/',
        LOWER(REPLACE(name, ' ', '-')),
        '.webp'
    ),
    name,
    1
FROM exercises
WHERE name IN (
    'Bench Press',
    'Incline Dumbbell Press',
    'Chest Fly',
    'Push Up',
    'Cable Crossover',

    'Lat Pulldown',
    'Seated Cable Row',
    'Bent Over Row',
    'Pull Up',
    'Single Arm Dumbbell Row',

    'Shoulder Press',
    'Lateral Raise',
    'Front Raise',
    'Reverse Fly',
    'Face Pull',

    'Biceps Curl',
    'Hammer Curl',
    'Preacher Curl',
    'Triceps Pushdown',
    'Overhead Triceps Extension',

    'Back Squat',
    'Leg Press',
    'Leg Extension',
    'Leg Curl',
    'Calf Raise',

    'Hip Thrust',
    'Glute Kickback',
    'Bulgarian Split Squat',
    'Glute Bridge',
    'Romanian Deadlift',

    'Crunch',
    'Leg Raise',
    'Cable Crunch',
    'Russian Twist',
    'Dead Bug',

    'Treadmill Walking',
    'Stationary Cycling',
    'Elliptical Training',
    'Rowing Machine',
    'Stair Climber'
);


-- MODULE 7: USERS AND ADDRESSES


-- Sample Users

INSERT INTO users (
    first_name,
    last_name,
    email,
    password_hash,
    phone,
    role,
    status
)
VALUES
(
    'FitForge',
    'Admin',
    'admin@fitforge.example',
    '$2b$12$aWE2DF/S.GgoBANDjKVVQOw3pFLEmWfq4XXT/0D.bn.WO71e6HO.e',
    NULL,
    'admin',
    'inactive'
),
(
    'James',
    'Wilson',
    'james@example.com',
    '$2b$12$EcvbXBC2COwi38jbGW.YD.pvH2Wj5byNd1d3t4uYrDCVvmTAgxwYm',
    '0000000001',
    'customer',
    'inactive'
),
(
    'Sarah',
    'Brown',
    'sarah@example.com',
    '$2b$12$39QsMNY7gkmyMVxkb2PXsu31UkkFpDmqb60wZMoij4CNEp2IqSUcO',
    '0000000002',
    'customer',
    'inactive'
),
(
    'Michael',
    'Lee',
    'michael@example.com',
    '$2b$12$G7zLVYxgYXMPZ3pFW25tfeVHWy2TvTO5Z5JBFLgKDpQBpia1cK6eu',
    '0000000003',
    'customer',
    'inactive'
),
(
    'Emma',
    'Smith',
    'emma@example.com',
    '$2b$12$0k3o7tW86BUiIbusWkSt9eR.lUPhgKCeC1nGIRQliv2TkzOJXO8cq',
    '0000000004',
    'customer',
    'inactive'
),
(
    'Daniel',
    'Taylor',
    'daniel@example.com',
    '$2b$12$9x0jVfrJ9gXsWZMcoNkXHeCVlZtxirHPdi6wbPivkOYlFXn1nn3au',
    '0000000005',
    'customer',
    'inactive'
);


-- Sample Customer Addresses

INSERT INTO addresses (
    user_id,
    recipient_name,
    phone,
    address_line_1,
    address_line_2,
    suburb,
    state,
    postcode,
    country,
    is_default
)
VALUES
(
    (SELECT id FROM users WHERE email = 'james@example.com'),
    'James Wilson',
    '0000000001',
    '10 Demo Street',
    'Unit 2',
    'Sydney',
    'NSW',
    '2000',
    'Australia',
    TRUE
),
(
    (SELECT id FROM users WHERE email = 'sarah@example.com'),
    'Sarah Brown',
    '0000000002',
    '25 Demo Avenue',
    NULL,
    'Parramatta',
    'NSW',
    '2150',
    'Australia',
    TRUE
),
(
    (SELECT id FROM users WHERE email = 'michael@example.com'),
    'Michael Lee',
    '0000000003',
    '18 Sample Road',
    'Unit 5',
    'Chatswood',
    'NSW',
    '2067',
    'Australia',
    TRUE
),
(
    (SELECT id FROM users WHERE email = 'emma@example.com'),
    'Emma Smith',
    '0000000004',
    '42 Sample Street',
    NULL,
    'Bondi',
    'NSW',
    '2026',
    'Australia',
    TRUE
),
(
    (SELECT id FROM users WHERE email = 'daniel@example.com'),
    'Daniel Taylor',
    '0000000005',
    '36 Example Avenue',
    'Unit 3',
    'Newtown',
    'NSW',
    '2042',
    'Australia',
    TRUE
);


-- MODULE 8: SHOPPING CARTS


-- Sample Shopping Carts

INSERT INTO carts (user_id)
SELECT id
FROM users
WHERE email IN (
    'james@example.com',
    'sarah@example.com',
    'michael@example.com',
    'emma@example.com',
    'daniel@example.com'
);


-- Sample Cart Items

INSERT INTO cart_items (
    cart_id,
    product_id,
    quantity
)
VALUES

-- James Wilson

(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'james@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-EQ-001'),
    1
),
(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'james@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-BS-001'),
    2
),

-- Sarah Brown

(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'sarah@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-SW-002'),
    2
),
(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'sarah@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-SW-001'),
    1
),

-- Michael Lee

(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'michael@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-SU-001'),
    1
),
(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'michael@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-SU-002'),
    1
),

-- Emma Smith

(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'emma@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-RC-001'),
    1
),
(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'emma@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-RC-003'),
    1
),

-- Daniel Taylor

(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'daniel@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-AC-001'),
    1
),
(
    (
        SELECT c.id
        FROM carts c
        JOIN users u ON c.user_id = u.id
        WHERE u.email = 'daniel@example.com'
    ),
    (SELECT id FROM products WHERE sku = 'FF-BS-005'),
    1
);


-- MODULE 9: ORDERS


-- Sample Orders

INSERT INTO orders (
    user_id,
    order_number,
    subtotal,
    shipping_fee,
    discount_amount,
    total_amount,
    currency,
    status,
    recipient_name,
    shipping_phone,
    shipping_address_line_1,
    shipping_address_line_2,
    shipping_suburb,
    shipping_state,
    shipping_postcode,
    shipping_country,
    created_at,
    updated_at
)
SELECT
    u.id,
    s.order_number,
    s.subtotal,
    0.00,
    0.00,
    s.subtotal,
    'AUD',
    s.order_status,
    a.recipient_name,
    a.phone,
    a.address_line_1,
    a.address_line_2,
    a.suburb,
    a.state,
    a.postcode,
    a.country,
    s.order_date,
    s.order_date
FROM (
    SELECT
        'FF-0001' AS order_number,
        'james@example.com' AS email,
        119.97 AS subtotal,
        'delivered' AS order_status,
        '2026-12-01 09:00:00' AS order_date

    UNION ALL
    SELECT 'FF-0002', 'sarah@example.com',
        99.97, 'shipped', '2026-12-03 10:30:00'

    UNION ALL
    SELECT 'FF-0003', 'michael@example.com',
        84.98, 'processing', '2026-12-05 11:00:00'

    UNION ALL
    SELECT 'FF-0004', 'emma@example.com',
        42.98, 'processing', '2026-12-06 12:30:00'

    UNION ALL
    SELECT 'FF-0005', 'daniel@example.com',
        74.98, 'confirmed', '2026-12-07 08:30:00'

    UNION ALL
    SELECT 'FF-0006', 'james@example.com',
        64.98, 'confirmed', '2026-12-08 09:30:00'

    UNION ALL
    SELECT 'FF-0007', 'sarah@example.com',
        114.98, 'confirmed', '2026-12-09 14:00:00'

    UNION ALL
    SELECT 'FF-0008', 'michael@example.com',
        69.98, 'pending', UTC_TIMESTAMP()

    UNION ALL
    SELECT 'FF-0009', 'emma@example.com',
        137.98, 'pending', UTC_TIMESTAMP()

    UNION ALL
    SELECT 'FF-0010', 'daniel@example.com',
        36.98, 'cancelled', '2026-12-10 15:00:00'

) AS s
JOIN users u
    ON u.email = s.email
JOIN addresses a
    ON a.user_id = u.id
    AND a.is_default = TRUE;

-- Sample Order Items

INSERT INTO order_items (
    order_id,
    product_id,
    product_name,
    product_sku,
    quantity,
    unit_price,
    line_total,
    created_at
)
SELECT
    o.id,
    p.id,
    p.name,
    p.sku,
    s.quantity,
    p.price,
    p.price * s.quantity,
    o.created_at
FROM (
    -- Order FF-0001
    SELECT
        'FF-0001' AS order_number,
        'FF-EQ-001' AS sku,
        1 AS quantity

    UNION ALL
    SELECT 'FF-0001', 'FF-BS-001', 2

    -- Order FF-0002
    UNION ALL
    SELECT 'FF-0002', 'FF-SW-001', 1
    UNION ALL
    SELECT 'FF-0002', 'FF-SW-002', 2

    -- Order FF-0003
    UNION ALL
    SELECT 'FF-0003', 'FF-SU-001', 1
    UNION ALL
    SELECT 'FF-0003', 'FF-SU-002', 1

    -- Order FF-0004
    UNION ALL
    SELECT 'FF-0004', 'FF-RC-001', 1
    UNION ALL
    SELECT 'FF-0004', 'FF-RC-003', 1

    -- Order FF-0005
    UNION ALL
    SELECT 'FF-0005', 'FF-AC-001', 1
    UNION ALL
    SELECT 'FF-0005', 'FF-BS-005', 1

    -- Order FF-0006
    UNION ALL
    SELECT 'FF-0006', 'FF-EQ-002', 1
    UNION ALL
    SELECT 'FF-0006', 'FF-EQ-004', 1

    -- Order FF-0007
    UNION ALL
    SELECT 'FF-0007', 'FF-SW-004', 1
    UNION ALL
    SELECT 'FF-0007', 'FF-SW-005', 1

    -- Order FF-0008
    UNION ALL
    SELECT 'FF-0008', 'FF-SU-005', 1
    UNION ALL
    SELECT 'FF-0008', 'FF-BS-001', 1

    -- Order FF-0009
    UNION ALL
    SELECT 'FF-0009', 'FF-RC-002', 1
    UNION ALL
    SELECT 'FF-0009', 'FF-RC-004', 1

    -- Order FF-0010
    UNION ALL
    SELECT 'FF-0010', 'FF-AC-003', 1
    UNION ALL
    SELECT 'FF-0010', 'FF-AC-004', 1

) AS s
JOIN orders o
    ON o.order_number = s.order_number
JOIN products p
    ON p.sku = s.sku;


-- MODULE 10: PAYMENTS


-- Sample Payments

INSERT INTO payments (
    order_id,
    provider,
    transaction_id,
    amount,
    currency,
    status,
    refunded_amount,
    failure_reason,
    paid_at,
    created_at,
    updated_at
)
SELECT
    o.id,
    'stripe',

    CASE
        WHEN o.status IN (
            'confirmed',
            'processing',
            'shipped',
            'delivered'
        )
        THEN CONCAT('demo_pi_', o.order_number)
        ELSE NULL
    END,

    o.total_amount,
    o.currency,

    CASE
        WHEN o.status = 'pending'
            THEN 'pending'
        WHEN o.status = 'cancelled'
            THEN 'cancelled'
        ELSE 'succeeded'
    END,

    0.00,

    CASE
        WHEN o.status = 'cancelled'
            THEN 'Demo order cancelled before payment.'
        ELSE NULL
    END,

    CASE
        WHEN o.status IN (
            'confirmed',
            'processing',
            'shipped',
            'delivered'
        )
        THEN DATE_ADD(o.created_at, INTERVAL 1 MINUTE)
        ELSE NULL
    END,

    o.created_at,

    CASE
        WHEN o.status = 'pending'
            THEN o.created_at
        WHEN o.status = 'cancelled'
            THEN DATE_ADD(o.created_at, INTERVAL 5 MINUTE)
        ELSE DATE_ADD(o.created_at, INTERVAL 1 MINUTE)
    END

FROM orders o
WHERE o.order_number IN (
    'FF-0001', 'FF-0002', 'FF-0003',
    'FF-0004', 'FF-0005', 'FF-0006',
    'FF-0007', 'FF-0008', 'FF-0009',
    'FF-0010'
);

-- Sample Order Status History

INSERT INTO order_status_history (
    order_id,
    changed_by,
    old_status,
    new_status,
    notes,
    created_at
)
SELECT
    o.id,

    CASE
        WHEN h.new_status IN (
            'processing',
            'shipped',
            'delivered'
        )
        THEN (
            SELECT id
            FROM users
            WHERE email = 'admin@fitforge.example'
        )

        WHEN h.new_status = 'cancelled'
            THEN o.user_id

        ELSE NULL
    END,

    h.old_status,
    h.new_status,
    h.notes,

    DATE_ADD(
        o.created_at,
        INTERVAL h.offset_minutes MINUTE
    )

FROM orders o

JOIN (
    SELECT
        CAST(NULL AS CHAR(20)) AS old_status,
        'pending' AS new_status,
        'Order created.' AS notes,
        0 AS offset_minutes

    UNION ALL
    SELECT
        'pending',
        'confirmed',
        'Simulated payment confirmed.',
        1

    UNION ALL
    SELECT
        'confirmed',
        'processing',
        'Order is being prepared.',
        10

    UNION ALL
    SELECT
        'processing',
        'shipped',
        'Order dispatched for delivery.',
        1440

    UNION ALL
    SELECT
        'shipped',
        'delivered',
        'Order delivered to customer.',
        4320

    UNION ALL
    SELECT
        'pending',
        'cancelled',
        'Customer cancelled the order.',
        5

) AS h

ON (
    h.new_status = 'pending'

    OR (
        h.new_status = 'confirmed'
        AND o.status IN (
            'confirmed',
            'processing',
            'shipped',
            'delivered'
        )
    )

    OR (
        h.new_status = 'processing'
        AND o.status IN (
            'processing',
            'shipped',
            'delivered'
        )
    )

    OR (
        h.new_status = 'shipped'
        AND o.status IN (
            'shipped',
            'delivered'
        )
    )

    OR (
        h.new_status = 'delivered'
        AND o.status = 'delivered'
    )

    OR (
        h.new_status = 'cancelled'
        AND o.status = 'cancelled'
    )
)

WHERE o.order_number IN (
    'FF-0001', 'FF-0002', 'FF-0003',
    'FF-0004', 'FF-0005', 'FF-0006',
    'FF-0007', 'FF-0008', 'FF-0009',
    'FF-0010'
);
-- Synchronize Order Update Timestamps

UPDATE orders o
JOIN (
    SELECT
        order_id,
        MAX(created_at) AS last_status_change
    FROM order_status_history
    GROUP BY order_id
) h ON o.id = h.order_id
SET o.updated_at = h.last_status_change
WHERE o.order_number IN (
    'FF-0001', 'FF-0002', 'FF-0003',
    'FF-0004', 'FF-0005', 'FF-0006',
    'FF-0007', 'FF-0008', 'FF-0009',
    'FF-0010'
);

-- MODULE 11: INVENTORY TRANSACTIONS

-- MODULE 11: INVENTORY TRANSACTIONS

-- Initial Stock Transactions

INSERT INTO inventory_transactions (
    product_id,
    order_id,
    performed_by,
    transaction_type,
    quantity_change,
    stock_before,
    stock_after,
    reserved_before,
    reserved_after,
    notes,
    created_at
)
SELECT
    p.id,
    NULL,
    (
        SELECT id
        FROM users
        WHERE role = 'admin'
        ORDER BY id
        LIMIT 1
    ),
    'restock',
    p.stock_quantity,
    0,
    p.stock_quantity,
    0,
    0,
    CONCAT('Initial stock for ', p.sku),
    DATE_SUB(
        (SELECT MIN(created_at) FROM orders),
        INTERVAL 1 DAY
    )
FROM products p;

-- Order Inventory Transactions

INSERT INTO inventory_transactions (
    product_id,
    order_id,
    performed_by,
    transaction_type,
    quantity_change,
    stock_before,
    stock_after,
    reserved_before,
    reserved_after,
    notes,
    created_at
)
SELECT
    e.product_id,
    e.order_id,
    e.performed_by,
    e.transaction_type,
    e.stock_delta,

    CAST(p.stock_quantity AS SIGNED)
        + e.cumulative_stock - e.stock_delta,

    CAST(p.stock_quantity AS SIGNED)
        + e.cumulative_stock,

    CAST(p.reserved_quantity AS SIGNED)
        + e.cumulative_reserved - e.reserved_delta,

    CAST(p.reserved_quantity AS SIGNED)
        + e.cumulative_reserved,

    e.notes,
    e.event_at

FROM (
    SELECT
        events.*,

        SUM(events.stock_delta) OVER (
            PARTITION BY events.product_id
            ORDER BY
                events.event_at,
                events.order_id,
                events.event_rank
            ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
        ) AS cumulative_stock,

        SUM(events.reserved_delta) OVER (
            PARTITION BY events.product_id
            ORDER BY
                events.event_at,
                events.order_id,
                events.event_rank
            ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
        ) AS cumulative_reserved

    FROM (

        -- Reserve products for every order

        SELECT
            oi.product_id,
            o.id AS order_id,
            o.user_id AS performed_by,
            'reserve' AS transaction_type,
            0 AS stock_delta,
            CAST(oi.quantity AS SIGNED) AS reserved_delta,
            CONCAT(
                'Stock reserved for ',
                o.order_number
            ) AS notes,
            o.created_at AS event_at,
            1 AS event_rank
        FROM order_items oi
        INNER JOIN orders o
            ON o.id = oi.order_id

        UNION ALL

        -- Complete sales for successful payments

        SELECT
            oi.product_id,
            o.id,
            NULL,
            'sale',
            -CAST(oi.quantity AS SIGNED),
            -CAST(oi.quantity AS SIGNED),
            CONCAT(
                'Sale completed for ',
                o.order_number
            ),
            pay.paid_at,
            2
        FROM order_items oi
        INNER JOIN orders o
            ON o.id = oi.order_id
        INNER JOIN payments pay
            ON pay.order_id = o.id
        WHERE pay.status = 'succeeded'

        UNION ALL

        -- Release stock for cancelled orders

        SELECT
            oi.product_id,
            o.id,
            o.user_id,
            'release',
            0,
            -CAST(oi.quantity AS SIGNED),
            CONCAT(
                'Stock released for ',
                o.order_number
            ),
            o.updated_at,
            2
        FROM order_items oi
        INNER JOIN orders o
            ON o.id = oi.order_id
        WHERE o.status = 'cancelled'

    ) AS events

) AS e

INNER JOIN products p
    ON p.id = e.product_id

ORDER BY
    e.event_at,
    e.order_id,
    e.event_rank,
    e.product_id;

-- Synchronize Product Stock Quantities

UPDATE products p

INNER JOIN (
    SELECT
        product_id,

        SUM(
            CAST(stock_after AS SIGNED)
            - CAST(stock_before AS SIGNED)
        ) AS final_stock_quantity,

        SUM(
            CAST(reserved_after AS SIGNED)
            - CAST(reserved_before AS SIGNED)
        ) AS final_reserved_quantity

    FROM inventory_transactions
    GROUP BY product_id

) AS inventory_summary

ON inventory_summary.product_id = p.id

SET
    p.stock_quantity =
        inventory_summary.final_stock_quantity,

    p.reserved_quantity =
        inventory_summary.final_reserved_quantity;

-- SAMPLE DATA VERIFICATION

-- Verify Sample Data Record Counts

SELECT 'users' AS table_name,
       COUNT(*) AS actual_records,
       6 AS expected_records
FROM users

UNION ALL

SELECT 'addresses', COUNT(*), 5
FROM addresses

UNION ALL

SELECT 'categories', COUNT(*), 6
FROM categories

UNION ALL

SELECT 'products', COUNT(*), 30
FROM products

UNION ALL

SELECT 'product_images', COUNT(*), 30
FROM product_images

UNION ALL

SELECT 'exercise_categories', COUNT(*), 8
FROM exercise_categories

UNION ALL

SELECT 'exercises', COUNT(*), 40
FROM exercises

UNION ALL

SELECT 'exercise_images', COUNT(*), 40
FROM exercise_images

UNION ALL

SELECT 'carts', COUNT(*), 5
FROM carts

UNION ALL

SELECT 'cart_items', COUNT(*), 10
FROM cart_items

UNION ALL

SELECT 'orders', COUNT(*), 10
FROM orders

UNION ALL

SELECT 'order_items', COUNT(*), 20
FROM order_items

UNION ALL

SELECT 'order_status_history', COUNT(*), 25
FROM order_status_history

UNION ALL

SELECT 'payments', COUNT(*), 10
FROM payments

UNION ALL

SELECT 'inventory_transactions', COUNT(*), 66
FROM inventory_transactions;

-- Verify Order Status Distribution

SELECT
    status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY status;

-- Verify Payment Status Distribution

SELECT
    status,
    COUNT(*) AS total_payments,
    SUM(amount) AS total_amount
FROM payments
GROUP BY status
ORDER BY status;

-- Verify Inventory Transaction Distribution

SELECT
    transaction_type,
    COUNT(*) AS total_transactions
FROM inventory_transactions
GROUP BY transaction_type
ORDER BY transaction_type;

-- Verify Product Stock Quantities

SELECT
    SUM(stock_quantity) AS total_stock,
    SUM(reserved_quantity) AS total_reserved,
    SUM(stock_quantity - reserved_quantity)
        AS total_available
FROM products;

-- Verify Invalid Product Stock

SELECT
    COUNT(*) AS invalid_stock_records
FROM products
WHERE reserved_quantity > stock_quantity;


-- Verify Invalid Inventory Transactions

SELECT
    COUNT(*) AS invalid_inventory_records
FROM inventory_transactions
WHERE reserved_before > stock_before
   OR reserved_after > stock_after;