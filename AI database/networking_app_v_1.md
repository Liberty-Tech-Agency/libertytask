### 1. Description (50 words)
A mobile-first networking app to structure, filter, and recall professional contacts fast. Designed for busy entrepreneurs, it allows quick entry, smart tagging, and intuitive grouping. Its unique value is a clean, distraction-free UI optimized for efficient filtering. Ideal for founders, business developers, and solo professionals building high-quality networks.

### 2. Platforms
- **Mobile**: iOS (iPhone) / Android (phones)
- **Web**: Limited portal (for backups only)
- **Tablet**: Native optimization: Yes
- **Desktop**: None
- **Other**: None

### 3. Admin Back Office
- **No**

### 4. User Journeys (V1)
- **Add contact manually**: Home → Tap "+" → Enter info → Save
- **View contact details**: Home → Tap contact → View info, notes, tags
- **Edit contact**: Contact detail → Tap "Edit" → Modify info → Save
- **Filter by tag/location**: Home → Tap filter icon → Select tags/locations → View grouped results

### 4.1. Future User Journeys (V1.1+)
- **Import from LinkedIn**: LinkedIn → Share profile → Open app → Auto-fill contact (V1.1)
- **Tag & categorize**: Contact screen → Tap tags → Add custom tags → Save (V1.2)
- **Prioritize contact**: Contact screen → Tap "Star" → Mark as priority → Sorted top (V1.2)

### 5. Complete Features List

#### Complex Features (Future Versions)
- Integration with LinkedIn for contact import (via shared links) - V1.1
- Local data encryption for contact info - V2.0

#### Standard Features

**User Management**
- No login or authentication (personal offline app)
- Local-only profile setup (optional name/avatar for owner)

**Content & Media**
- Manual media/photo upload (contact profile images)
- Tag-based organization

**Social & Engagement**
- No social features or messaging (by design)
- Ability to add context notes per contact

**Business Logic**
- None

**Technical Features**
- Offline-first with local storage
- Filter by tag, location, and job title
- Minimal analytics (total contacts count)
- Multi-language support not required in V1
- Accessibility: font scaling, color contrast options

**Other Features**
- Prioritization (mark contact as "priority")
- Contact grouping (by location, job title, tags)
- Notes field per contact
- Optional fields: email, phone number, LinkedIn URL
- Manual "last interaction" date tracking

### 6. V1 Screens List

#### Core Navigation
- **Home**: List of contacts, filter menu, add button
- **Contact Detail**: Read-only contact view with tags, notes, priority mark, edit button
- **Add Contact**: Manual entry screen with fields (name, job, skills, location, photo, tags, notes, email, phone, LinkedIn URL, last interaction)
- **Edit Contact**: Modify all fields including tags/notes

#### Additional Screens
- **Empty State**: Encouragement to add first contact

**Total V1 Screen Count: 5 core screens**

### 6.1. Future Screens (Not in V1)
- **Filter View**: Select tags, job titles, or cities to group contacts visually (Not needed - inline filtering sufficient)
- **Tag Manager**: Create, rename or delete tags (Not needed - tags created inline with autocomplete)
- **Error/Offline**: Friendly UI for network errors (Not needed - basic error handling sufficient)

### 6.2. Tag Management Approach (V1)
Tags are managed inline during contact creation/editing:
- Users type tag names in the tag field
- Autocomplete suggests existing tags as they type
- New tags are automatically created when added to a contact
- No dedicated tag management screen needed

---

### 7. Contact Model

Each contact is saved with the following fields:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | UUID | Yes | Unique identifier |
| full_name | String | Yes | Full name of the contact |
| photo | Image (URI) | No | Profile image (optional) |
| job_title | String | Yes | Contact's professional title |
| location | String | Yes | City or general area |
| skills | String[] | Yes | Key skills or specialties |
| tags | String[] | No | User-defined tags |
| context_note | String | No | Short context of the encounter |
| notes | String | No | Extended notes and observations |
| email | String | No | Optional email address |
| phone_number | String | No | Optional phone contact |
| linkedin_url | String | No | Optional LinkedIn profile link |
| priority | Boolean | No | Marked as high-priority contact |
| date_added | DateTime | Yes | Auto-generated on creation |
| last_interaction | Date | No | Manually set by user |

All data is stored in Supabase with SQL tables. Encrypted fields are handled at rest where needed.

---

### 8. Filtering and Grouping Logic

The app uses a visual filter-first approach to navigate the contact list. There is no free-text search in V1. Instead, users interact via grouped visual filters with contextual logic:

- The user selects one or more filters from: **Tags**, **Location (City)**, or **Job Title**.
- The resulting list is automatically grouped depending on the selected filter:
  - If filtered by **Location**, results are grouped by **Job Title**.
  - If filtered by **Job Title**, results are grouped by **Location**.
  - If filtered by **Tag**, grouping depends on whether location or job title is also selected. If not, default is by **Job Title**.
- The user can select **multiple tags/locations/job titles**.
- A small dropdown menu allows **sorting** within each group by:
  - Name (A-Z)
  - Date added
  - Last interaction date

This system allows structured browsing and discovery, optimized for fast, visual filtering rather than typing or search-based navigation.

---

### 9. Version Roadmap

#### V1.0 (Current) - Core Contact Management
**Focus**: Essential contact management with clean, functional UI
- ✅ Home screen with filtering and grouping
- ✅ Add/Edit contact forms with all fields
- ✅ Contact detail view (read-only)
- ✅ Priority contact system
- ✅ Tag system with autocomplete
- ✅ Photo management
- ✅ Empty states

#### V1.1 (Next) - LinkedIn Integration
**Focus**: Professional network import capabilities
- 🔄 LinkedIn profile import via shared links
- 🔄 Auto-fill contact information from LinkedIn
- 🔄 Enhanced professional networking features

#### V1.2 (Future) - Advanced Contact Management
**Focus**: Enhanced user experience and contact interaction
- 🔄 Direct tag management from contact detail view
- 🔄 Quick priority toggle from contact detail
- 🔄 Enhanced contact interaction workflows
- 🔄 Improved contact organization features

#### V2.0 (Long-term) - Security & Scale
**Focus**: Enterprise-ready features
- 🔄 Local data encryption for sensitive information
- 🔄 Advanced backup and sync options
- 🔄 Performance optimizations for large contact lists

