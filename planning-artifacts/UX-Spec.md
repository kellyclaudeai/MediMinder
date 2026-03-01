# UX Specification: MediMinder

## Design Principles
- **Clarity First**: Large, readable text for elderly users
- **Minimal Friction**: One-tap to log medication taken
- **Trust & Reliability**: Health-focused, professional aesthetic
- **Calm & Supportive**: Avoid aggressive notifications

## Color Palette
- Primary: Soft Blue (#4A90E2) - Trust, medical
- Secondary: Mint Green (#50C878) - Health, success
- Accent: Warm Orange (#FF9F43) - Reminders, attention
- Background: Off-White (#F8F9FA)
- Text: Dark Gray (#2C3E50)

## Typography
- SF Pro Display (iOS native)
- Medication names: 20pt, semibold
- Times: 24pt, bold (for at-a-glance scanning)
- Body text: 16pt, regular

## Screen Structure (7 screens)

### 1. Onboarding
- Welcome message with app benefits
- Illustration: Pills + clock
- Permission requests (notifications)
- CTA: "Add Your First Medication"

### 2. Home/Today
- Header: Date, adherence streak
- Medication cards: Name, dosage, time, status (pending/taken/missed)
- Quick action: Checkmark button to mark as taken
- Bottom nav: Home, Add, History, Settings

### 3. Add Medication
- Form fields:
  - Medication name (autocomplete)
  - Dosage (e.g., "10mg")
  - Frequency (Daily, Twice daily, Custom)
  - Time picker(s)
  - Pill color/shape (visual identifier)
- Photo upload (premium)
- Save button

### 4. Medication Detail
- Full medication info
- Edit button
- Schedule overview
- Adherence chart (last 7 days)
- Delete option

### 5. History
- Calendar view with color-coded days
- List view: Past medications with timestamps
- Filter: By medication, date range
- Export report (premium)

### 6. Settings
- Profile
- Notifications settings
- Subscription status
- Premium upgrade CTA (for free users)
- Support & About

### 7. Paywall
- Feature comparison (Free vs Premium)
- Pricing options (monthly/yearly)
- "Start 7-Day Free Trial" CTA
- Testimonials or trust badges
- "Restore Purchases" link

## Interactions
- Swipe on medication card: Edit or Delete
- Long press: Quick reschedule
- Haptic feedback on check-off
- Celebration animation on adherence streak milestones

## Accessibility
- VoiceOver support
- Dynamic Type (adjustable text sizes)
- High contrast mode
- Reduced motion option
