# Specification: Zakat Fitrah Management System

**Feature:** Zakat Fitrah Payment & Administration  
**Version:** 1.0.0  
**Last Updated:** 2024-01-01  
**Status:** Requirements Phase

---

## 📋 Table of Contents
1. [Overview](#overview)
2. [Requirements](#requirements)
3. [Design](#design)
4. [Implementation Tasks](#implementation-tasks)
5. [Testing Strategy](#testing-strategy)

---

## 1. Overview

### 1.1 Purpose
Membangun sistem administrasi pembayaran zakat fitrah untuk amilin (pengurus zakat) yang memudahkan pencatatan, pengelolaan, dan pelaporan transaksi zakat.

### 1.2 Scope
**In Scope:**
- ✅ Input transaksi bayar zakat fitrah (single page form)
- ✅ Master data muzakki (pembayar zakat)
- ✅ Riwayat transaksi
- ✅ Dashboard statistik
- ✅ Laporan tahunan
- ✅ Bottom navigation (5 tabs)
- ✅ Always online (no offline mode)
- ✅ Settings harga zakat (admin only)

**Out of Scope (Future):**
- ❌ Zakat Mal
- ❌ Print receipt (save data only for now)
- ❌ Offline mode
- ❌ Export Excel
- ❌ Push notifications
- ❌ Multiple amil collaboration

### 1.3 Users
- **Admin:** Full access + settings management
- **Amilin:** Input transaksi + view reports

### 1.4 Key Decisions
- Form: Single page (faster for experienced users)
- Muzakki: Manual input (jarang repeat, no autocomplete needed)
- Receipt: Save data only (print later phase)
- Connectivity: Always online
- Reports: Annual summary
- Settings: Admin only

---

## 2. Requirements

### 2.1 Functional Requirements

#### FR-1: Bottom Navigation
**Priority:** HIGH  
**Description:** Aplikasi memiliki bottom navigation dengan 5 tabs

| Tab | Icon | Function | Access |
|-----|------|----------|--------|
| Beranda | 🏠 home | Dashboard & quick stats | All |
| Transaksi | 💰 payment | Input bayar zakat | All |
| Riwayat | 📋 history | List transaksi | All |
| Laporan | 📊 analytics | Reports & statistics | All |
| Profil | 👤 person | Settings & logout | All |

**Acceptance Criteria:**
- Navigation tetap visible saat scroll
- Active tab highlighted dengan warna berbeda
- Smooth transition between tabs
- Badge notification untuk pending items (future)

---

#### FR-2: Dashboard (Beranda)
**Priority:** HIGH  
**Description:** Menampilkan ringkasan statistik dan quick actions

**Data Displayed:**
1. **Today's Stats:**
   - Total transaksi hari ini
   - Total jiwa hari ini
   - Total zakat terkumpul (Rp)
   - Total beras terkumpul (kg)

2. **Period Stats (Current Month):**
   - Total transaksi bulan ini
   - Total muzakki bulan ini
   - Total zakat (Rp + kg)
   - Trend comparison vs last month

3. **Quick Actions:**
   - Button: Bayar Zakat (navigate to form)
   - Button: Lihat Riwayat
   - Button: Lihat Laporan

**Acceptance Criteria:**
- Load stats in <2 seconds
- Refresh on pull-to-refresh
- Show loading skeleton while fetching
- Handle empty state gracefully
- Auto refresh setelah input transaksi baru

---

#### FR-3: Input Transaksi Zakat Fitrah
**Priority:** CRITICAL  
**Description:** Form untuk input pembayaran zakat fitrah (single page)

**Form Fields:**

**Section 1: Data Muzakki**
| Field | Type | Required | Validation | Notes |
|-------|------|----------|------------|-------|
| Nama Lengkap | Text | Yes | Min 3 chars | - |
| NIK | Text | No | 16 digits if filled | Optional |
| No. HP | Text | Yes | 10-13 digits, starts with 08 | Format: 08xxxxxxxxxx |
| Alamat | Textarea | Yes | Min 10 chars | Full address |

**Section 2: Data Zakat**
| Field | Type | Required | Validation | Notes |
|-------|------|----------|------------|-------|
| Jumlah Jiwa | Number | Yes | Min 1, Max 100 | Tanggungan |
| Jenis Bayar | Radio | Yes | beras OR uang | Default: beras |
| Jumlah Beras | Number | Conditional | Min 0.1 kg if beras | Show if beras selected |
| Jumlah Uang | Number | Conditional | Min Rp 1,000 if uang | Show if uang selected |
| Tanggal Bayar | Date | Yes | <= today | Default: today |
| Keterangan | Textarea | No | Max 500 chars | Optional notes |

**Auto Calculations:**
- If beras: `total_kg = jumlah_jiwa × 2.5`
- If uang: `total_rp = jumlah_jiwa × harga_per_jiwa` (from settings)
- Show equivalent: "~ X kg beras" or "~ Rp X"

**Acceptance Criteria:**
- Real-time validation on blur
- Show error messages inline
- Disable submit if validation fails
- Show loading during submit
- Success message + navigate to transaction detail
- Clear form after success
- Handle server errors gracefully
- Transaction code auto-generated: `ZF-YYYYMMDD-XXXX`

---

#### FR-4: Riwayat Transaksi
**Priority:** HIGH  
**Description:** List semua transaksi zakat dengan filter dan search

**Display:**
- List transaksi (newest first)
- Show: Date, Muzakki name, Amount, Type (badge)
- Pagination: 20 items per page
- Pull to refresh

**Features:**
1. **Search:** By muzakki name or transaction code
2. **Filter:**
   - Date range (from - to)
   - Payment type (beras/uang/all)
   - Month quick filter (current, last month, custom)
3. **Sort:** Date (newest/oldest), Amount (high/low)

**Actions:**
- Tap item → Detail view
- Long press → Quick actions (future: delete, edit)

**Acceptance Criteria:**
- Load initial 20 items in <2s
- Infinite scroll or pagination
- Empty state for no data
- Show loading skeleton
- Filter applies immediately
- Search debounced (500ms)

---

#### FR-5: Detail Transaksi
**Priority:** MEDIUM  
**Description:** Show detail lengkap transaksi

**Data Displayed:**
```
Kode: ZF-20240101-0001
Status: ✅ Sukses
Tanggal: 01 Januari 2024, 10:30

━━━━━━━━━━━━━━━━━━━━━━

MUZAKKI
Nama: Ahmad Rizki
NIK: 3201234567890123
No. HP: 081234567890
Alamat: Jl. Merdeka No. 123, Jakarta

━━━━━━━━━━━━━━━━━━━━━━

ZAKAT FITRAH
Jumlah Jiwa: 5 orang
Jenis Bayar: 🌾 Beras
Jumlah: 12.5 kg
Setara: Rp 350,000

Keterangan: 
- Dibayar lengkap untuk 1 keluarga

━━━━━━━━━━━━━━━━━━━━━━

PETUGAS
Dicatat oleh: Admin User
Waktu Input: 01 Jan 2024, 10:30
```

**Actions:**
- Button: Kembali
- Future: Edit, Delete, Print Receipt

**Acceptance Criteria:**
- Load detail in <1s
- Show all transaction data
- Format numbers & dates properly
- Handle missing optional fields

---

#### FR-6: Laporan Tahunan
**Priority:** MEDIUM  
**Description:** Statistik dan laporan per tahun

**Data:**
1. **Summary Cards:**
   - Total Transaksi
   - Total Muzakki Unik
   - Total Zakat (Rp)
   - Total Beras (kg)

2. **Monthly Breakdown:**
   - Chart/Graph transaksi per bulan
   - Table: Bulan, Transaksi, Muzakki, Total Zakat

3. **Top Stats:**
   - Busiest month
   - Average per transaction
   - Payment method distribution (pie chart)

4. **Year Selector:**
   - Dropdown: 2024, 2023, 2022, etc.

**Acceptance Criteria:**
- Default: Current year
- Load data in <3s
- Show empty state if no data
- Charts responsive & readable
- Data export (future phase)

---

#### FR-7: Profil & Settings
**Priority:** MEDIUM  
**Description:** User profile dan app settings

**User Section:**
- Profile info (read-only)
- Refresh profile button
- Logout button

**Admin Settings (Admin Only):**
- ⚙️ Pengaturan Zakat
  - Harga beras per kg: Rp [____]
  - Zakat fitrah per jiwa: [___] kg
  - Save button

**Acceptance Criteria:**
- Settings hanya muncul jika role = admin
- Validate settings input
- Show success after save
- Logout confirm dialog
- Clear token after logout

---

### 2.2 Non-Functional Requirements

#### NFR-1: Performance
- API response time: <2s for read, <3s for write
- App startup: <3s
- Page transition: <500ms
- Smooth scrolling: 60fps

#### NFR-2: Security
- All API calls with Bearer token
- Validate all input server-side
- Role-based access (admin vs amilin)
- SQL injection prevention (Eloquent ORM)
- XSS prevention (input sanitization)

#### NFR-3: Usability
- Mobile-first design
- Touch-friendly (min 44pt touch targets)
- Clear error messages in Indonesian
- Consistent UI/UX across screens
- Loading states for all async operations

#### NFR-4: Reliability
- Graceful error handling
- Retry failed requests (max 3x)
- Show user-friendly error messages
- Log errors for debugging
- Handle network interruptions

#### NFR-5: Maintainability
- Modular code structure
- Reusable components
- Clear naming conventions
- Documented complex logic
- Separation of concerns (MVC + Service layer)

#### NFR-6: Scalability
- Database indexed properly
- Efficient queries (eager loading)
- Pagination for large datasets
- Caching for frequently accessed data
- Prepared for horizontal scaling

---

### 2.3 Business Rules

#### BR-1: Zakat Calculation
- Default fitrah amount: 2.5 kg beras per jiwa
- Rice price configurable by admin
- Money payment = jiwa × price_per_kg × 2.5

#### BR-2: Transaction Code
- Format: `ZF-YYYYMMDD-XXXX`
- ZF = Zakat Fitrah
- YYYYMMDD = Date
- XXXX = Sequential number (padded 4 digits)
- Must be unique

#### BR-3: Date Validation
- Payment date cannot be future
- Payment date cannot be >1 year ago
- Default to today's date

#### BR-4: Role Permissions
| Feature | Admin | Amilin |
|---------|-------|--------|
| Input Transaksi | ✅ | ✅ |
| View Riwayat | ✅ | ✅ |
| View Laporan | ✅ | ✅ |
| Edit Settings | ✅ | ❌ |
| Edit Transaksi | ✅ | ❌ |
| Delete Transaksi | ✅ | ❌ |

#### BR-5: Data Validation
- Phone must be valid Indonesian format
- NIK must be 16 digits if provided
- Amount must be positive
- Address minimum 10 characters
- Name minimum 3 characters

---

## 3. Design

### 3.1 Database Schema

#### Table: `muzakkis`
```sql
CREATE TABLE muzakkis (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    nik VARCHAR(16) NULLABLE,
    phone VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    
    INDEX idx_name (name),
    INDEX idx_phone (phone)
);
```

#### Table: `zakat_types`
```sql
CREATE TABLE zakat_types (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(100) NOT NULL UNIQUE,
    description TEXT NULLABLE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);

-- Seed data
INSERT INTO zakat_types (name, slug, description) VALUES
('Zakat Fitrah', 'fitrah', 'Zakat yang wajib dikeluarkan pada bulan Ramadan'),
('Zakat Mal', 'mal', 'Zakat harta yang mencapai nisab');
```

#### Table: `zakat_transactions`
```sql
CREATE TABLE zakat_transactions (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    transaction_code VARCHAR(50) NOT NULL UNIQUE,
    muzakki_id BIGINT UNSIGNED NOT NULL,
    zakat_type_id BIGINT UNSIGNED NOT NULL,
    payment_type ENUM('beras', 'uang') NOT NULL,
    number_of_people INT NOT NULL DEFAULT 1,
    amount_rice DECIMAL(10,2) DEFAULT 0 COMMENT 'in kg',
    amount_money DECIMAL(15,2) DEFAULT 0 COMMENT 'in Rp',
    payment_date DATE NOT NULL,
    notes TEXT NULLABLE,
    recorded_by BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    
    FOREIGN KEY (muzakki_id) REFERENCES muzakkis(id) ON DELETE RESTRICT,
    FOREIGN KEY (zakat_type_id) REFERENCES zakat_types(id) ON DELETE RESTRICT,
    FOREIGN KEY (recorded_by) REFERENCES users(id) ON DELETE RESTRICT,
    
    INDEX idx_transaction_code (transaction_code),
    INDEX idx_payment_date (payment_date),
    INDEX idx_zakat_type (zakat_type_id),
    INDEX idx_recorded_by (recorded_by)
);
```

#### Table: `zakat_settings`
```sql
CREATE TABLE zakat_settings (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    key VARCHAR(100) NOT NULL UNIQUE,
    value TEXT NOT NULL,
    description TEXT NULLABLE,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);

-- Seed data
INSERT INTO zakat_settings (key, value, description) VALUES
('rice_price_per_kg', '28000', 'Harga beras per kg dalam Rupiah'),
('fitrah_rice_per_person', '2.5', 'Jumlah beras zakat fitrah per jiwa dalam kg');
```

### 3.2 API Endpoints

#### Authentication (Existing) ✅
```
POST   /api/v1/auth/login
POST   /api/v1/auth/logout
GET    /api/v1/auth/profile
POST   /api/v1/auth/refresh-token
```

#### Dashboard
```
GET    /api/v1/dashboard
Response: {
  "success": true,
  "data": {
    "today": {
      "total_transactions": 15,
      "total_people": 45,
      "total_money": 1260000,
      "total_rice": 112.5
    },
    "month": {
      "total_transactions": 150,
      "total_muzakki": 120,
      "total_money": 12600000,
      "total_rice": 1125.0,
      "trend": "+15%"
    }
  }
}
```

#### Muzakki Management
```
GET    /api/v1/muzakkis?search=&page=1
POST   /api/v1/muzakkis
GET    /api/v1/muzakkis/{id}
PUT    /api/v1/muzakkis/{id}
DELETE /api/v1/muzakkis/{id}
```

#### Zakat Transactions
```
GET    /api/v1/zakat-transactions?page=1&search=&type=&from=&to=
POST   /api/v1/zakat-transactions
GET    /api/v1/zakat-transactions/{id}
PUT    /api/v1/zakat-transactions/{id}      [Admin only]
DELETE /api/v1/zakat-transactions/{id}      [Admin only]
```

#### Reports
```
GET    /api/v1/reports/annual?year=2024
Response: {
  "success": true,
  "data": {
    "year": 2024,
    "summary": {
      "total_transactions": 1500,
      "total_muzakki": 1200,
      "total_money": 126000000,
      "total_rice": 11250.0
    },
    "monthly": [
      {"month": 1, "transactions": 100, "muzakki": 80, "total": 8400000},
      ...
    ],
    "by_payment_type": {
      "beras": 60,
      "uang": 40
    }
  }
}
```

#### Settings (Admin Only)
```
GET    /api/v1/settings
PUT    /api/v1/settings
Response: {
  "success": true,
  "data": {
    "rice_price_per_kg": 28000,
    "fitrah_rice_per_person": 2.5
  }
}
```

### 3.3 Flutter Structure

```
lib/
├── config/
│   └── api_config.dart
│
├── models/
│   ├── muzakki.dart
│   ├── zakat_transaction.dart
│   ├── zakat_type.dart
│   ├── dashboard_stats.dart
│   └── zakat_settings.dart
│
├── services/
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── muzakki_service.dart
│   ├── transaction_service.dart
│   ├── dashboard_service.dart
│   └── settings_service.dart
│
├── screens/
│   ├── auth/
│   │   ├── splash_screen.dart
│   │   └── login_screen.dart
│   │
│   ├── main_screen.dart                    [Bottom Nav Container]
│   │
│   ├── dashboard/
│   │   ├── dashboard_screen.dart
│   │   └── widgets/
│   │       ├── stats_card.dart
│   │       ├── today_stats_section.dart
│   │       ├── month_stats_section.dart
│   │       └── quick_actions.dart
│   │
│   ├── transaction/
│   │   ├── add_transaction_screen.dart     [MAIN FOCUS]
│   │   ├── transaction_list_screen.dart
│   │   ├── transaction_detail_screen.dart
│   │   └── widgets/
│   │       ├── muzakki_form_section.dart
│   │       ├── zakat_form_section.dart
│   │       ├── payment_type_selector.dart
│   │       └── transaction_list_item.dart
│   │
│   ├── report/
│   │   ├── annual_report_screen.dart
│   │   └── widgets/
│   │       ├── summary_cards.dart
│   │       ├── monthly_chart.dart
│   │       └── payment_type_chart.dart
│   │
│   └── profile/
│       ├── profile_screen.dart
│       └── widgets/
│           └── settings_section.dart
│
├── widgets/                                 [Shared/Reusable]
│   ├── custom_button.dart
│   ├── custom_text_field.dart
│   ├── custom_dropdown.dart
│   ├── loading_overlay.dart
│   ├── empty_state.dart
│   ├── error_view.dart
│   └── bottom_nav_bar.dart
│
└── utils/
    ├── constants.dart
    ├── formatters.dart                     [Currency, Date]
    ├── validators.dart                     [Form validation]
    └── helpers.dart                        [Utility functions]
```

---

## 4. Implementation Tasks

### Phase 1: Backend Foundation (Days 1-2)
- [ ] **Task 1.1:** Create migrations (muzakkis, zakat_types, zakat_transactions, zakat_settings)
- [ ] **Task 1.2:** Create models with relationships
- [ ] **Task 1.3:** Create seeders (types, settings, sample data)
- [ ] **Task 1.4:** Run migrations & seed database

### Phase 2: Backend Services & API (Days 3-5)
- [ ] **Task 2.1:** DashboardService & DashboardController
- [ ] **Task 2.2:** MuzakkiService & MuzakkiController
- [ ] **Task 2.3:** TransactionService & TransactionController (CRUD)
- [ ] **Task 2.4:** ReportService & ReportController
- [ ] **Task 2.5:** SettingsService & SettingsController (admin only)
- [ ] **Task 2.6:** Create Request validation classes
- [ ] **Task 2.7:** Create Resource classes for API responses
- [ ] **Task 2.8:** Add API routes to routes/api/v1.php
- [ ] **Task 2.9:** Test all APIs with Postman

### Phase 3: Flutter Models & Services (Day 6)
- [ ] **Task 3.1:** Create Dart models (Muzakki, Transaction, etc.)
- [ ] **Task 3.2:** Create service classes (dashboard, transaction, etc.)
- [ ] **Task 3.3:** Update api_config.dart with new endpoints

### Phase 4: Flutter Bottom Navigation (Day 7)
- [ ] **Task 4.1:** Create main_screen.dart with bottom nav
- [ ] **Task 4.2:** Create placeholder screens for each tab
- [ ] **Task 4.3:** Implement navigation logic
- [ ] **Task 4.4:** Style bottom nav bar

### Phase 5: Dashboard Screen (Day 8)
- [ ] **Task 5.1:** Create dashboard_screen.dart
- [ ] **Task 5.2:** Create stats widgets (today, month)
- [ ] **Task 5.3:** Integrate dashboard API
- [ ] **Task 5.4:** Add pull-to-refresh

### Phase 6: Transaction Form (Days 9-11) **PRIORITY**
- [ ] **Task 6.1:** Create add_transaction_screen.dart
- [ ] **Task 6.2:** Create muzakki_form_section widget
- [ ] **Task 6.3:** Create zakat_form_section widget
- [ ] **Task 6.4:** Create payment_type_selector widget
- [ ] **Task 6.5:** Implement form validation
- [ ] **Task 6.6:** Implement auto-calculation logic
- [ ] **Task 6.7:** Integrate create transaction API
- [ ] **Task 6.8:** Add success/error handling
- [ ] **Task 6.9:** Test all scenarios

### Phase 7: Transaction History (Days 12-13)
- [ ] **Task 7.1:** Create transaction_list_screen.dart
- [ ] **Task 7.2:** Create transaction_list_item widget
- [ ] **Task 7.3:** Implement search functionality
- [ ] **Task 7.4:** Implement filter (date range, type)
- [ ] **Task 7.5:** Implement pagination
- [ ] **Task 7.6:** Create transaction_detail_screen.dart

### Phase 8: Reports (Day 14)
- [ ] **Task 8.1:** Create annual_report_screen.dart
- [ ] **Task 8.2:** Create summary cards widget
- [ ] **Task 8.3:** Create monthly breakdown chart
- [ ] **Task 8.4:** Integrate report API
- [ ] **Task 8.5:** Add year selector

### Phase 9: Profile & Settings (Day 15)
- [ ] **Task 9.1:** Update profile_screen.dart
- [ ] **Task 9.2:** Create settings_section widget (admin only)
- [ ] **Task 9.3:** Integrate settings API
- [ ] **Task 9.4:** Add role-based visibility

### Phase 10: Polish & Testing (Days 16-17)
- [ ] **Task 10.1:** Create shared widgets (buttons, text fields, etc.)
- [ ] **Task 10.2:** Add loading states everywhere
- [ ] **Task 10.3:** Add empty states
- [ ] **Task 10.4:** Add error handling
- [ ] **Task 10.5:** Test all user flows
- [ ] **Task 10.6:** Fix bugs
- [ ] **Task 10.7:** Performance optimization
- [ ] **Task 10.8:** UI/UX refinement

---

## 5. Testing Strategy

### 5.1 Backend Testing
- [ ] Unit tests for Services
- [ ] API tests for all endpoints
- [ ] Validation tests for Requests
- [ ] Database relationship tests

### 5.2 Frontend Testing
- [ ] Widget tests for key components
- [ ] Integration tests for user flows
- [ ] API integration tests
- [ ] Form validation tests

### 5.3 Manual Testing Scenarios
1. **Happy Path:** Input transaksi lengkap → Success
2. **Validation:** Submit form dengan data invalid → Error messages
3. **Calculation:** Ubah jumlah jiwa → Auto calculate
4. **Payment Type:** Switch beras ↔ uang → Form adjust
5. **Search:** Cari transaksi by name/code → Result filtered
6. **Filter:** Filter by date range → Result filtered
7. **Report:** Select different year → Data updated
8. **Settings (Admin):** Update price → Saved successfully
9. **Logout:** Logout → Redirect to login
10. **Network Error:** Disconnect → Show error message

---

## 6. Success Criteria

### 6.1 Functional
- ✅ Amilin dapat input transaksi zakat fitrah < 2 menit
- ✅ Semua validasi berjalan dengan benar
- ✅ Auto calculation akurat 100%
- ✅ Riwayat transaksi dapat dicari & difilter
- ✅ Laporan tahunan menampilkan data akurat
- ✅ Settings hanya dapat diakses admin
- ✅ Bottom navigation berfungsi smooth

### 6.2 Non-Functional
- ✅ App load time < 3 detik
- ✅ API response time < 2 detik
- ✅ Zero crash dalam testing
- ✅ UI responsive di semua screen size
- ✅ Code coverage > 70%

### 6.3 User Acceptance
- ✅ Amilin mengerti cara pakai tanpa training
- ✅ Form mudah diisi (< 10 tap/input)
- ✅ Error messages jelas dan helpful
- ✅ Visual design modern dan clean

---

## 7. Notes & Assumptions

### Assumptions
1. All amilin have stable internet connection
2. Transactions input <100 per day
3. Database can handle 100k+ transactions
4. Admin updates settings <1x per month
5. Reports mostly viewed, not exported

### Constraints
1. Must use existing auth system
2. Mobile-only (no web version)
3. Indonesian language only
4. No multi-currency support

### Dependencies
- Laravel 13 + Sanctum
- Flutter 3.x
- MySQL 8.x
- Existing auth infrastructure

### Risks & Mitigation
| Risk | Impact | Mitigation |
|------|--------|------------|
| Network failure during submit | Data loss | Add loading state + retry logic |
| Duplicate transaction code | Data conflict | Use DB unique constraint + transaction |
| Slow query on reports | Bad UX | Add indexes + caching |
| Complex calculations error | Wrong data | Add unit tests + validation |

---

## 8. Future Enhancements

**Phase 2 (Next iteration):**
- Print/export receipt (PDF)
- Edit & delete transactions (admin)
- Zakat Mal module
- Export Excel reports
- Multi-amil collaboration
- Offline mode with sync
- Push notifications
- Analytics dashboard
- Backup & restore
- Audit log

---

## 9. Appendix

### A. Glossary
- **Amilin:** Pengurus/petugas zakat
- **Muzakki:** Orang yang membayar zakat
- **Zakat Fitrah:** Zakat yang wajib dikeluarkan di bulan Ramadan
- **Nisab:** Batas minimum harta yang wajib dizakati

### B. References
- Laravel Documentation: https://laravel.com/docs
- Flutter Documentation: https://flutter.dev/docs
- Islamic Finance Principles
- Indonesian Zakat Regulations

### C. Change Log
| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0.0 | 2024-01-01 | System | Initial specification |

---

**Specification Status:** ✅ Requirements Complete - Ready for Design Phase

**Next Steps:**
1. Review & approval
2. Start implementation Phase 1 (Backend Foundation)
3. Daily standups for progress tracking
4. Weekly demo for stakeholder feedback
