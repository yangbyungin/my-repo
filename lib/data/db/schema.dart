class AppSchema {
  static const int version = 1;

  static const List<String> createStatements = [
    '''
    CREATE TABLE app_settings (
      id INTEGER PRIMARY KEY,
      gemini_api_key TEXT NULL,
      gemini_model TEXT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE nutrition_goals (
      id INTEGER PRIMARY KEY,
      kcal REAL NOT NULL,
      net_carb_g REAL NOT NULL,
      protein_g REAL NOT NULL,
      fat_g REAL NOT NULL,
      sugar_g REAL NULL,
      sodium_mg REAL NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE meals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      eaten_at TEXT NOT NULL,
      source TEXT NOT NULL,
      image_path TEXT NULL,
      gemini_raw_json TEXT NULL,
      note TEXT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE meal_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      meal_id INTEGER NOT NULL,
      menu_name TEXT NOT NULL,
      kcal REAL NULL,
      net_carb_g REAL NULL,
      protein_g REAL NULL,
      fat_g REAL NULL,
      sugar_g REAL NULL,
      sodium_mg REAL NULL,
      sort_order INTEGER NOT NULL,
      user_edited INTEGER NOT NULL,
      FOREIGN KEY (meal_id) REFERENCES meals(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE mounjaro_doses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      dosed_at TEXT NOT NULL,
      site TEXT NULL,
      dose_amount REAL NULL,
      dose_unit TEXT NULL,
      note TEXT NULL,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE inbody_records (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      measured_at TEXT NOT NULL,
      weight_kg REAL NULL,
      skeletal_muscle_kg REAL NULL,
      body_fat_percent REAL NULL,
      visceral_fat REAL NULL,
      source TEXT NOT NULL,
      image_path TEXT NULL,
      gemini_raw_json TEXT NULL,
      note TEXT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE eye_body_entries (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      recorded_on TEXT NOT NULL UNIQUE,
      front_image_path TEXT NULL,
      side_image_path TEXT NULL,
      inbody_record_id INTEGER NULL,
      weight_kg REAL NULL,
      note TEXT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (inbody_record_id) REFERENCES inbody_records(id)
    )
    ''',
    '''
    CREATE TABLE condition_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      logged_at TEXT NOT NULL,
      bloating INTEGER NULL,
      gas INTEGER NULL,
      bowel_movement INTEGER NULL,
      note TEXT NULL,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE supplements (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      dose_text TEXT NULL,
      is_active INTEGER NOT NULL,
      sort_order INTEGER NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE supplement_time_slots (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      label TEXT NOT NULL,
      sort_order INTEGER NOT NULL,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE supplement_checks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      supplement_id INTEGER NOT NULL,
      time_slot_id INTEGER NOT NULL,
      checked_on TEXT NOT NULL,
      taken INTEGER NOT NULL,
      checked_at TEXT NULL,
      UNIQUE(supplement_id, time_slot_id, checked_on),
      FOREIGN KEY (supplement_id) REFERENCES supplements(id) ON DELETE CASCADE,
      FOREIGN KEY (time_slot_id) REFERENCES supplement_time_slots(id) ON DELETE CASCADE
    )
    ''',
    'CREATE INDEX idx_meals_eaten_at ON meals(eaten_at)',
    'CREATE INDEX idx_mounjaro_dosed_at ON mounjaro_doses(dosed_at)',
    'CREATE INDEX idx_inbody_measured_at ON inbody_records(measured_at)',
    'CREATE INDEX idx_eye_body_recorded_on ON eye_body_entries(recorded_on)',
    'CREATE INDEX idx_condition_logged_at ON condition_logs(logged_at)',
    'CREATE INDEX idx_supplement_checks_on ON supplement_checks(checked_on)',
  ];
}
