# LibertyTask - Complete UX/UI Specification Document

**Version**: 1.0
**Last Updated**: January 2026
**Target Platform**: Flutter (iOS & Android)
**Author**: UX/UI Specification for Liberty Tech

---

## Table of Contents

1. [App Overview & Philosophy](#1-app-overview--philosophy)
2. [Information Architecture](#2-information-architecture)
3. [Screen-by-Screen Specifications](#3-screen-by-screen-specifications)
4. [Component Specifications](#4-component-specifications)
5. [Interaction Patterns](#5-interaction-patterns)
6. [Animation Specifications](#6-animation-specifications)
7. [Visual Design Specifications](#7-visual-design-specifications)
8. [Edge Cases & Empty States](#8-edge-cases--empty-states)
9. [Accessibility Considerations](#9-accessibility-considerations)
10. [Technical Implementation Notes](#10-technical-implementation-notes)

---

## 1. App Overview & Philosophy

### 1.1 Core Purpose

LibertyTask is a personal task management app designed specifically for Anas, CEO of Liberty Tech. The app addresses a critical behavioral insight: **the user procrastinates when seeing all tasks at once**. The solution is an anti-procrastination design that shows only the immediate next actions while hiding the overwhelming backlog.

### 1.2 Design Philosophy

#### Anti-Procrastination First
- **Show less, accomplish more**: Display only 1-3 next tasks per project by default
- **Progressive revelation**: Full task lists hidden in "Planning Mode"
- **Immediate clarity**: At any moment, the user knows exactly what to do next
- **Completion momentum**: Completing a task automatically reveals the next one, creating a satisfying flow

#### Mental Model Alignment
The app mirrors how Anas structures his work:
- **6 distinct project contexts** that map to his mental categories
- **Time blocking approach**: 1-2 hours per project, focused work
- **Client urgency tracking**: Visual priority system for client management

#### Premium Experience
Following the Liberty Tech design system:
- Dark, sophisticated aesthetic
- Glassmorphism and glow effects
- Smooth, purposeful animations
- Generous whitespace for cognitive breathing room

### 1.3 User Context

| Attribute | Detail |
|-----------|--------|
| Primary User | Anas (CEO, 32 years old) |
| Usage Pattern | Throughout workday, desk-based |
| Work Style | Time blocking (1-2h per project) |
| Active Clients | 5-10 at any time |
| Project Tables | 6 fixed categories |
| Key Challenge | Procrastination from task overload |
| Device | Mobile (iOS/Android) |

### 1.4 Success Metrics

1. **Reduced decision paralysis**: User immediately knows next action
2. **Increased completion rate**: Momentum from sequential task revelation
3. **Client visibility**: Never miss urgent client needs
4. **Zero friction**: Adding and completing tasks feels effortless

---

## 2. Information Architecture

### 2.1 App Structure Overview

```
LibertyTask
|
+-- Home Screen (Default View)
|   |-- Header (App title + Planning Mode toggle)
|   |-- Scrollable Project Sections (6 sections)
|   |   |-- Liberty Tech
|   |   |-- Spec Liberty
|   |   |-- Liberty Syria City
|   |   |-- Clients (Special behavior)
|   |   |-- Personal
|   |   +-- Go to Qatar
|   +-- Floating Action Button (optional quick add)
|
+-- Planning Mode Screen
|   |-- Same 6 sections structure
|   |-- All tasks visible per section
|   +-- Drag & drop reordering enabled
|
+-- Task Detail Modal
|   |-- Task information
|   |-- Subtasks list
|   +-- Actions (complete, edit, delete)
|
+-- Client Tasks Modal
|   |-- Client name header
|   |-- Tasks for this client only
|   +-- Quick add for client-specific tasks
|
+-- Settings Screen (Future consideration)
    |-- Section order customization
    |-- Notification preferences
    +-- Theme adjustments
```

### 2.2 Navigation Pattern

**Primary Pattern**: Single-page scrollable with collapsible sections

**Rationale**:
- Eliminates navigation decisions
- All projects visible at a glance (collapsed state)
- Reduces taps required for any action
- Maintains context awareness at all times

### 2.3 Project Sections Hierarchy

| Order | Section Name | Type | Default State |
|-------|--------------|------|---------------|
| 1 | Liberty Tech | Standard | Expanded |
| 2 | Spec Liberty | Standard | Collapsed |
| 3 | Liberty Syria City | Standard | Collapsed |
| 4 | Clients | Special | Expanded |
| 5 | Personal | Standard | Collapsed |
| 6 | Go to Qatar | Standard | Collapsed |

**Note**: First section (Liberty Tech) and Clients section default to expanded state on app launch.

### 2.4 Data Model Concepts

```
Project
  - id: String
  - name: String
  - order: Int
  - isExpanded: Boolean
  - tasks: List<Task>

Task
  - id: String
  - projectId: String
  - title: String
  - urgency: Enum (low, medium, high)
  - order: Int
  - isCompleted: Boolean
  - completedAt: DateTime?
  - subtasks: List<Subtask>
  - clientId: String? (only for tasks linked to clients)

Subtask
  - id: String
  - taskId: String
  - title: String
  - isCompleted: Boolean
  - order: Int

Client
  - id: String
  - name: String
  - urgency: Enum (low, medium, high)
  - tasks: List<Task> (derived from tasks with this clientId)
```

---

## 3. Screen-by-Screen Specifications

### 3.1 Home Screen (Main Scrollable View)

#### Purpose
The primary interface where users spend 95% of their time. Shows only the next 1-3 tasks per project to maintain focus and prevent overwhelm.

#### Layout Structure

```
+--------------------------------------------------+
|  [Status Bar - System]                            |
+--------------------------------------------------+
|                                                   |
|  LibertyTask                    [Planning Mode]   |  <- Header
|                                                   |
+--------------------------------------------------+
|                                                   |
|  +--------------------------------------------+  |
|  | [v] Liberty Tech                     [+]   |  |  <- Section Header
|  +--------------------------------------------+  |
|  |                                            |  |
|  |  [ ] Task title here                  [!]  |  |  <- Task Item
|  |                                            |  |
|  |  [ ] Another task                     [!!] |  |  <- Task Item (urgent)
|  |                                            |  |
|  |  [    + Add task...                    ]   |  |  <- Quick Add
|  |                                            |  |
|  +--------------------------------------------+  |
|                                                   |
|  +--------------------------------------------+  |
|  | [>] Spec Liberty                     [+]   |  |  <- Collapsed Section
|  +--------------------------------------------+  |
|                                                   |
|  +--------------------------------------------+  |
|  | [>] Liberty Syria City               [+]   |  |  <- Collapsed Section
|  +--------------------------------------------+  |
|                                                   |
|  +--------------------------------------------+  |
|  | [v] Clients                                |  |  <- Special Section
|  +--------------------------------------------+  |
|  |                                            |  |
|  |  [Client A]  [glow]                        |  |  <- Client Item (urgent)
|  |                                            |  |
|  |  [Client B]                                |  |  <- Client Item
|  |                                            |  |
|  |  [Client C]                                |  |  <- Client Item
|  |                                            |  |
|  +--------------------------------------------+  |
|                                                   |
|  +--------------------------------------------+  |
|  | [>] Personal                         [+]   |  |  <- Collapsed Section
|  +--------------------------------------------+  |
|                                                   |
|  +--------------------------------------------+  |
|  | [>] Go to Qatar                      [+]   |  |  <- Collapsed Section
|  +--------------------------------------------+  |
|                                                   |
|  [Bottom Safe Area - 34px on iOS]                |
+--------------------------------------------------+
```

#### Header Specifications

| Element | Specification |
|---------|---------------|
| Container Height | 56px |
| Horizontal Padding | 20px |
| Background | Transparent (inherits from body gradient) |
| App Title | "LibertyTask" |
| Title Font | 20px, Bold (600), White |
| Title Glow | Subtle cyan glow (0 0 20px rgba(6, 182, 212, 0.3)) |
| Planning Mode Button | Ghost button style, right-aligned |
| Button Text | "Planning Mode" |
| Button Font | 14px, Medium (500), Slate 300 (#cbd5e1) |
| Button Padding | 12px horizontal, 8px vertical |
| Button Border Radius | 8px |
| Button Hover State | Background: White at 10% opacity |

#### Scrollable Content Area

| Property | Value |
|----------|-------|
| Top Padding | 16px (below header) |
| Bottom Padding | 100px (ensures last section scrolls above nav) |
| Horizontal Padding | 16px |
| Section Spacing | 12px between sections |
| Scroll Physics | BouncingScrollPhysics (iOS feel) |
| Overscroll Indicator | None (hide Android glow) |

#### Task Visibility Rules (CRITICAL)

**Default Mode (Home Screen)**:
1. Show only tasks where `isCompleted = false`
2. Group tasks by their `urgency` level
3. Display maximum 3 tasks per section
4. Priority display order: high urgency first, then medium, then low
5. Within same urgency level, display by `order` field (ascending)

**Example Scenario**:
- Section has 10 incomplete tasks
- 2 high urgency, 3 medium urgency, 5 low urgency
- Display: 2 high urgency + 1 medium urgency = 3 tasks shown

**When a task is completed**:
1. Animate task out (see Animation section)
2. Next task in queue automatically appears
3. Maintain the 3-task maximum

---

### 3.2 Planning Mode Screen

#### Purpose
Full visibility and reorganization of all tasks. Used for weekly/daily planning sessions, not regular task execution.

#### Visual Differentiation from Home
- Header background: Subtle violet tint (rgba(139, 92, 246, 0.1))
- "Planning Mode" badge: Active state with cyan background
- All tasks visible (no 3-task limit)
- Drag handles visible on each task

#### Layout Structure

```
+--------------------------------------------------+
|  [Status Bar - System]                            |
+--------------------------------------------------+
|                                                   |
|  LibertyTask                   [Exit Planning]    |  <- Modified Header
|  PLANNING MODE                                    |  <- Subtitle Badge
|                                                   |
+--------------------------------------------------+
|                                                   |
|  +--------------------------------------------+  |
|  | [v] Liberty Tech                    (12)   |  |  <- Shows task count
|  +--------------------------------------------+  |
|  |                                            |  |
|  |  [=] [ ] High urgency task 1        [!]   |  |  <- Drag handle [=]
|  |  [=] [ ] High urgency task 2        [!]   |  |
|  |  [=] [ ] Medium task 1              [!!]  |  |
|  |  [=] [ ] Medium task 2              [!!]  |  |
|  |  [=] [ ] Low task 1                       |  |
|  |  [=] [ ] Low task 2                       |  |
|  |  [=] [ ] Low task 3                       |  |
|  |  ... (all tasks visible)                  |  |
|  |                                            |  |
|  |  [    + Add task...                    ]   |  |
|  |                                            |  |
|  +--------------------------------------------+  |
|                                                   |
|  (Continue with all sections...)                 |
|                                                   |
+--------------------------------------------------+
```

#### Planning Mode Header

| Element | Specification |
|---------|---------------|
| Container Height | 72px (taller than home) |
| Background | Linear gradient overlay: rgba(139, 92, 246, 0.05) to transparent |
| "PLANNING MODE" Badge | Positioned below title |
| Badge Background | Cyan 500 at 20% opacity (#06b6d4 / 0.2) |
| Badge Text | "PLANNING MODE", 10px, Bold, Uppercase, Letter-spacing 0.1em |
| Badge Padding | 4px vertical, 10px horizontal |
| Badge Border Radius | 4px |
| Exit Button | "Exit Planning" - Primary button style (cyan gradient) |
| Exit Button Size | 14px font, 32px height |

#### Task Count Badge

Displayed next to section title in Planning Mode only.

| Property | Value |
|----------|-------|
| Format | "(X)" where X = total incomplete tasks |
| Font | 14px, Regular, Slate 400 |
| Margin Left | 8px from section title |

#### Drag Handle Specifications

| Property | Value |
|----------|-------|
| Icon | 6-dot grid (3 rows x 2 columns) |
| Size | 20px x 20px touch target, 12px visible |
| Color | Slate 500 (#64748b) |
| Position | Left edge of task item |
| Margin Right | 12px |
| Active State | Color changes to Cyan 400 |

#### Drag & Drop Behavior

1. **Initiate**: Long press (200ms) or immediate grab on handle
2. **Visual Feedback**:
   - Task elevates (scale 1.02, shadow increases)
   - Background becomes slightly more opaque (White at 8%)
   - Other tasks show insertion indicators
3. **Insertion Indicator**: 2px cyan line between tasks
4. **Drop Zone**: Full width of section
5. **Reorder Logic**: Updates `order` field for all affected tasks
6. **Cross-Section**: NOT supported (tasks stay in their project)

---

### 3.3 Task Detail Modal

#### Purpose
View task details, manage subtasks, and perform task actions. Triggered by tapping any task item.

#### Modal Container Specifications

| Property | Value |
|----------|-------|
| Type | Bottom sheet modal |
| Max Height | 80% of screen height |
| Min Height | 300px |
| Background | Slate 900 (#0f172a) at 95% opacity |
| Backdrop Blur | 24px (blur-xl) |
| Border | 1px solid White at 10% opacity |
| Border Radius | 24px top-left, 24px top-right, 0 bottom |
| Backdrop | Black at 50% opacity (tappable to dismiss) |

#### Layout Structure

```
+--------------------------------------------------+
|                                                   |
|                  [Drag Handle Bar]                |  <- 40px x 4px, rounded
|                                                   |
|  Task Title Goes Here                       [X]  |  <- Title + Close
|                                                   |
|  +--------------------------------------------+  |
|  |  [!] High Priority                         |  |  <- Urgency Badge
|  +--------------------------------------------+  |
|                                                   |
|  +--------------------------------------------+  |
|  |  SUBTASKS (3/5)                           |  |  <- Section Label
|  +--------------------------------------------+  |
|  |                                            |  |
|  |  [x] Completed subtask                     |  |  <- Subtask (done)
|  |  [x] Another done                          |  |
|  |  [x] Third completed                       |  |
|  |  [ ] Pending subtask                       |  |  <- Subtask (pending)
|  |  [ ] Another pending                       |  |
|  |                                            |  |
|  |  [    + Add subtask...                 ]   |  |  <- Subtask Quick Add
|  |                                            |  |
|  +--------------------------------------------+  |
|                                                   |
|  +--------------------------------------------+  |
|  |                                            |  |
|  |  [   Complete Task   ]    [Edit]  [Delete] |  |  <- Action Buttons
|  |                                            |  |
|  +--------------------------------------------+  |
|                                                   |
+--------------------------------------------------+
```

#### Modal Header Elements

| Element | Specification |
|---------|---------------|
| Drag Handle | 40px width, 4px height, Slate 600, centered, 12px from top |
| Title Container | Padding top 24px, horizontal padding 20px |
| Title Text | 18px, Semibold (600), White |
| Title Max Lines | 3 (ellipsis after) |
| Close Button | 32px x 32px, icon 20px, top-right corner |
| Close Icon | X symbol, Slate 400, hover: White |

#### Urgency Badge in Modal

| Property | Value |
|----------|-------|
| Container | Inline-flex, margin-top 12px |
| Background | Urgency color at 15% opacity |
| Border | 1px solid urgency color at 30% opacity |
| Border Radius | 6px |
| Padding | 6px vertical, 12px horizontal |
| Icon | Exclamation mark(s) based on level |
| Text | "Low Priority" / "Medium Priority" / "High Priority" |
| Font | 12px, Medium (500), Urgency color |

#### Subtasks Section

| Property | Value |
|----------|-------|
| Section Label | "SUBTASKS", 11px, Bold, Uppercase, Letter-spacing 0.05em, Slate 400 |
| Count Display | "(completed/total)", same style as label but Cyan 400 |
| List Margin Top | 12px |
| Subtask Item Height | 44px (touch-friendly) |
| Subtask Spacing | 4px between items |

#### Subtask Item Specifications

| State | Checkbox | Text Style | Background |
|-------|----------|------------|------------|
| Pending | Empty circle, White at 20% border | 15px, Regular, White | Transparent |
| Completed | Filled circle with check, Cyan gradient | 15px, Regular, Slate 500, strikethrough | Transparent |
| Hover/Focus | Ring glow appears | - | White at 5% |

#### Action Buttons Row

| Button | Type | Width | Height | Position |
|--------|------|-------|--------|----------|
| Complete Task | Primary (Emerald gradient) | Flexible (fills space) | 48px | Left |
| Edit | Ghost | 48px | 48px | Center-right |
| Delete | Ghost (danger) | 48px | 48px | Right |

**Complete Task Button**:
- Background: Gradient from Emerald 500 (#10b981) to Green 600 (#16a34a)
- Text: "Complete Task", 15px, Semibold, White
- Icon: Checkmark, 18px, left of text
- Glow: 0 0 20px rgba(16, 185, 129, 0.3)
- If all subtasks not complete: Show warning icon, text "Complete Anyway?"

**Edit Button**:
- Icon only: Pencil icon, 20px
- Color: Slate 400, hover: White
- Background: White at 5% on hover

**Delete Button**:
- Icon only: Trash icon, 20px
- Color: Rose 400 (#fb7185)
- Background: Rose 500 at 10% on hover
- Requires confirmation (see Interaction Patterns)

---

### 3.4 Client Tasks Modal

#### Purpose
Specialized modal for the Clients section. Shows only the tasks associated with a specific client, providing focused client management.

#### Trigger
Tapping any client item in the Clients section.

#### Modal Container
Same specifications as Task Detail Modal (bottom sheet style).

#### Layout Structure

```
+--------------------------------------------------+
|                                                   |
|                  [Drag Handle Bar]                |
|                                                   |
|  [Client Icon]  Client Name Here            [X]  |  <- Client Header
|  [!!!] Urgent                                    |  <- Urgency if high
|                                                   |
+--------------------------------------------------+
|                                                   |
|  TASKS FOR THIS CLIENT (4)                       |  <- Section Label
|                                                   |
|  +--------------------------------------------+  |
|  |                                            |  |
|  |  [ ] Task for client 1                [!]  |  |
|  |  [ ] Task for client 2               [!!]  |  |
|  |  [ ] Task for client 3                     |  |
|  |  [ ] Task for client 4                     |  |
|  |                                            |  |
|  +--------------------------------------------+  |
|                                                   |
|  [        + Add task for [Client Name]        ]  |  <- Quick Add
|                                                   |
+--------------------------------------------------+
```

#### Client Header Specifications

| Element | Specification |
|---------|---------------|
| Client Icon | 40px x 40px rounded rectangle (12px radius) |
| Icon Background | Gradient based on client initial (Cyan, Violet, or Emerald) |
| Icon Content | First letter of client name, 18px, Bold, White |
| Client Name | 18px, Semibold, White, max 1 line with ellipsis |
| Urgency Badge | Same as task urgency badge, positioned below name |

#### Task List in Client Modal

| Property | Value |
|----------|-------|
| Show All Tasks | Yes (no 3-task limit in modal) |
| Task Item Style | Same as home screen task items |
| Tapping Task | Opens Task Detail Modal (stacked modal) |
| Empty State | "No tasks for this client" message |

#### Quick Add in Client Modal

| Property | Value |
|----------|-------|
| Placeholder | "Add task for [Client Name]..." |
| Auto-association | New task automatically linked to this client |
| Also Appears In | Liberty Tech section (since client tasks are company tasks) |

---

### 3.5 Settings Screen (Future Consideration)

#### Potential Features
- Section order customization (drag to reorder project sections)
- Default expanded sections selection
- Notification preferences
- Data export/backup
- Theme adjustments (if light mode ever needed)

**Note**: Settings are NOT part of MVP. The app should work perfectly with sensible defaults.

---

## 4. Component Specifications

### 4.1 Project Section Component

The collapsible container for each project's tasks.

#### Section Header

```
+--------------------------------------------------+
|  [Chevron] Section Title                    [+]  |
+--------------------------------------------------+
```

| Property | Collapsed | Expanded |
|----------|-----------|----------|
| Height | 56px | 56px |
| Background | White at 2% opacity | White at 4% opacity |
| Border | 1px solid White at 8% opacity | 1px solid White at 12% opacity |
| Border Radius | 16px (all corners when collapsed) | 16px top, 0 bottom |
| Horizontal Padding | 16px | 16px |
| Chevron Icon | Rotated -90deg (pointing right) | Rotated 0deg (pointing down) |
| Chevron Size | 20px | 20px |
| Chevron Color | Slate 400 | Cyan 400 |
| Title Font | 16px, Semibold (600), White | 16px, Semibold (600), White |
| Quick Add Button | 28px x 28px, "+" icon | 28px x 28px, "+" icon |

#### Quick Add Button (in header)

| Property | Value |
|----------|-------|
| Size | 28px x 28px |
| Background | White at 5% opacity |
| Border | 1px solid White at 10% opacity |
| Border Radius | 8px |
| Icon | "+" symbol, 16px, Slate 400 |
| Hover Background | White at 10% opacity |
| Hover Icon Color | Cyan 400 |
| Active Scale | 0.95 |

#### Section Body (Expanded State)

| Property | Value |
|----------|-------|
| Background | White at 2% opacity |
| Border | 1px solid White at 8% opacity (sides and bottom only) |
| Border Radius | 0 top, 16px bottom |
| Padding | 12px |
| Task List Spacing | 8px between task items |
| Transition | Height: 300ms ease-out |

#### Clients Section Variation

The Clients section has unique behavior:
- No quick-add button in header
- Contains client items instead of task items
- No quick-add input at bottom

---

### 4.2 Task Item Component

The core interactive element representing a single task.

#### Layout

```
+--------------------------------------------------+
|  [Checkbox]  Task title text here...    [Urgency]|
+--------------------------------------------------+
```

#### Specifications

| Property | Value |
|----------|-------|
| Height | 52px minimum, flexible for long titles |
| Background | Transparent |
| Border | None |
| Border Radius | 12px |
| Horizontal Padding | 12px |
| Vertical Padding | 14px |
| Hover Background | White at 3% opacity |
| Active Background | White at 5% opacity |

#### Checkbox Component

| State | Appearance |
|-------|------------|
| Unchecked | 22px x 22px, 2px border, White at 25% opacity, border-radius 6px |
| Hover | Border color White at 40% opacity, subtle scale 1.05 |
| Checked | Background: Cyan to Blue gradient, White checkmark icon (14px) |
| Transition | All properties 200ms ease-out |

#### Task Title

| Property | Value |
|----------|-------|
| Font Size | 15px |
| Font Weight | Regular (400) |
| Color | White at 90% opacity |
| Completed Color | Slate 500, with strikethrough |
| Max Lines | 2 |
| Overflow | Ellipsis |
| Margin Left | 12px (from checkbox) |
| Margin Right | 12px (from urgency) |

#### Urgency Indicator (Right Side)

See detailed specification in section 4.5.

---

### 4.3 Client Item Component

Specialized component for the Clients section.

#### Layout

```
+--------------------------------------------------+
|  [Avatar]  Client Name                   [Glow]  |
+--------------------------------------------------+
```

#### Specifications

| Property | Value |
|----------|-------|
| Height | 56px |
| Background | White at 2% opacity |
| Border | 1px solid White at 8% opacity |
| Border Radius | 12px |
| Horizontal Padding | 12px |
| Margin Bottom | 8px |
| Hover Background | White at 5% opacity |
| Hover Border | White at 15% opacity |

#### Client Avatar

| Property | Value |
|----------|-------|
| Size | 36px x 36px |
| Border Radius | 10px |
| Background | Gradient based on name hash (Cyan/Violet/Emerald variations) |
| Content | First letter uppercase, 16px, Bold, White |

#### Gradient Assignment Logic

```dart
Color getClientGradient(String clientName) {
  int hash = clientName.hashCode;
  int index = hash.abs() % 3;

  switch (index) {
    case 0: // Cyan gradient
      return LinearGradient(Cyan500, Blue600);
    case 1: // Violet gradient
      return LinearGradient(Violet500, Purple600);
    case 2: // Emerald gradient
      return LinearGradient(Emerald500, Green600);
  }
}
```

#### Client Name Text

| Property | Value |
|----------|-------|
| Font Size | 15px |
| Font Weight | Medium (500) |
| Color | White |
| Max Lines | 1 |
| Overflow | Ellipsis |
| Margin Left | 12px |

#### Urgency Glow (for urgent clients)

When client has high urgency tasks, the entire card receives a glow effect:

| Property | Value |
|----------|-------|
| Glow Color | Based on highest urgency task |
| High | Rose/Red glow |
| Medium | Amber/Orange glow |
| Animation | Pulse (see Animation section) |
| Box Shadow | 0 0 20px [color] at 40% opacity |

---

### 4.4 Quick-Add Input Component

Inline input for rapidly adding new tasks.

#### Layout

```
+--------------------------------------------------+
|  [+]  Add a task...                              |
+--------------------------------------------------+
```

#### Default State

| Property | Value |
|----------|-------|
| Height | 44px |
| Background | White at 2% opacity |
| Border | 1px dashed White at 10% opacity |
| Border Radius | 10px |
| Horizontal Padding | 12px |
| Plus Icon | 16px, Slate 500, margin-right 10px |
| Placeholder Text | "Add a task...", 14px, Slate 500 |

#### Focus State

| Property | Value |
|----------|-------|
| Background | White at 4% opacity |
| Border | 1px solid Cyan 500 at 50% opacity |
| Ring | 0 0 0 3px Cyan 500 at 15% opacity |
| Plus Icon | Hidden |
| Input Text | 14px, White |
| Cursor Color | Cyan 400 |

#### Interaction

1. Tap to focus and begin typing
2. Press Enter/Return to submit
3. Task appears at bottom of visible list (lowest priority)
4. Input clears but maintains focus for rapid entry
5. Tap outside or swipe down to dismiss keyboard

---

### 4.5 Urgency Indicator Component

Visual indicator showing task priority level.

#### Three Urgency Levels

| Level | Icon | Color | Glow |
|-------|------|-------|------|
| Low | Single dot or none | Slate 500 | None |
| Medium | Double exclamation | Amber 400 (#fbbf24) | Subtle amber glow |
| High | Triple exclamation with glow | Rose 400 (#fb7185) | Animated pulse |

#### Visual Specifications

**Low Priority (Level 1)**:
- Icon: None (no indicator shown) OR small slate dot
- No animation
- Essentially invisible - default state

**Medium Priority (Level 2)**:
```
+--------+
|   !!   |
+--------+
```
| Property | Value |
|----------|-------|
| Container Size | 28px x 28px |
| Background | Amber 500 at 15% opacity |
| Border | 1px solid Amber 500 at 30% opacity |
| Border Radius | 8px |
| Icon | "!!" text, 12px, Bold, Amber 400 |
| Glow | box-shadow: 0 0 12px rgba(251, 191, 36, 0.25) |
| Animation | None (static glow) |

**High Priority (Level 3)**:
```
+--------+
|  !!!   |  <- With pulsing glow
+--------+
```
| Property | Value |
|----------|-------|
| Container Size | 28px x 28px |
| Background | Rose 500 at 20% opacity |
| Border | 1px solid Rose 500 at 40% opacity |
| Border Radius | 8px |
| Icon | "!!!" text, 11px, Bold, Rose 400 |
| Base Glow | box-shadow: 0 0 16px rgba(251, 113, 133, 0.4) |
| Animation | Pulse glow animation (see section 6) |

---

### 4.6 Modal Components

#### Backdrop

| Property | Value |
|----------|-------|
| Background | Black at 50% opacity |
| Tap Action | Dismiss modal |
| Transition | Opacity 200ms ease-out |

#### Bottom Sheet Container

| Property | Value |
|----------|-------|
| Max Height | 80% of screen |
| Background | Slate 900 (#0f172a) at 95% opacity |
| Backdrop Filter | blur(24px) |
| Border Top | 1px solid White at 10% opacity |
| Border Radius Top | 24px |
| Safe Area Padding | Respected at bottom |

#### Drag Handle

| Property | Value |
|----------|-------|
| Width | 40px |
| Height | 4px |
| Background | Slate 600 |
| Border Radius | 2px (full) |
| Position | Centered, 12px from top |
| Drag Behavior | Swipe down to dismiss |

---

## 5. Interaction Patterns

### 5.1 Collapsing/Expanding Sections

#### Trigger
- Tap anywhere on section header

#### Animation Sequence
1. Chevron rotates 90deg (200ms ease-out)
2. Section body height animates from 0 to auto (300ms ease-out)
3. Content fades in with slight upward motion (200ms ease-out, 100ms delay)

#### State Persistence
- Expanded/collapsed state saved to local storage
- Restored on app launch

### 5.2 Completing Tasks

#### Home Screen Completion

**Trigger**: Tap checkbox

**Sequence**:
1. Checkbox fills with gradient (200ms)
2. Checkmark icon scales in (150ms, spring effect)
3. Haptic feedback (light impact)
4. Task text gets strikethrough, fades to Slate 500 (200ms)
5. After 400ms delay: task slides right and fades out (300ms)
6. Next task slides in from left (300ms)
7. Task count in Planning Mode updates

#### Modal Completion (via "Complete Task" button)

**Sequence**:
1. Button press animation (scale 0.98, 100ms)
2. Success state: button background flashes emerald
3. Modal dismisses with slide-down animation
4. Home screen task animates out as above

### 5.3 Adding Tasks

#### Quick-Add Flow

1. Tap quick-add input area
2. Keyboard slides up, input focuses
3. Type task title
4. Press Enter/Return
5. New task animates in at bottom of list (slide from left, 200ms)
6. Input clears, remains focused
7. Press Enter with empty input OR tap outside to dismiss

#### Header Quick-Add Button (+)

1. Tap + button
2. Button scales down (0.95) then up
3. Quick-add input at bottom scrolls into view and focuses
4. Same flow as above

### 5.4 Drag and Drop (Planning Mode)

#### Initiation
- Long press task (200ms) OR immediate grab on drag handle

#### Active Drag State
```
Visual changes during drag:
- Dragged item: scale 1.02, shadow increases, opacity 0.9
- Background: White at 8% opacity
- Other items: slight fade (opacity 0.7)
- Drop zone: 2px cyan line appears between items
```

#### Drop Behavior
1. Release task over drop zone
2. Dragged item animates to new position (200ms spring)
3. Other items shuffle to accommodate (200ms)
4. Order numbers update in data model
5. Haptic feedback (medium impact)

#### Cancel Drag
- Release outside valid drop zone
- Item animates back to original position

### 5.5 Opening Modals

#### Task Modal

**Trigger**: Tap task item (not checkbox)

**Sequence**:
1. Backdrop fades in (200ms)
2. Modal slides up from bottom (300ms, cubic-bezier(0.32, 0.72, 0, 1))
3. Content fades in (200ms, 100ms delay)

#### Dismissal Options
1. Tap backdrop
2. Swipe down on modal
3. Tap X button
4. Complete task action

**Exit Sequence**:
1. Content fades out (150ms)
2. Modal slides down (250ms)
3. Backdrop fades out (200ms)

#### Client Modal
Same behavior as Task Modal, with stacking capability (can open Task Modal from within Client Modal).

### 5.6 Subtask Interactions

#### Completing Subtasks (in Modal)

1. Tap subtask checkbox
2. Checkbox fills, checkmark appears
3. Text gets strikethrough
4. Subtask count label updates "(X/Y)"
5. Completed subtasks move to bottom of list (optional, 300ms)

#### Adding Subtasks

1. Tap "Add subtask..." input
2. Type subtask text
3. Press Enter
4. New subtask appears at bottom of pending list
5. Input clears, remains focused

### 5.7 Delete Confirmation

#### Flow

1. Tap delete button (in Task Modal)
2. Modal content transitions to confirmation state (200ms fade)
3. Confirmation shows:
   - Warning icon (Rose colored)
   - "Delete this task?" text
   - "This action cannot be undone" subtext
   - [Cancel] [Delete] buttons
4. Cancel: returns to normal modal state
5. Delete:
   - Task removed from data
   - Modal dismisses
   - Home screen task animates out

---

## 6. Animation Specifications

### 6.1 Urgency Pulse Glow Animation

For high-priority tasks and urgent clients.

```dart
// Animation Definition
@keyframes urgencyPulse {
  0% {
    box-shadow: 0 0 12px rgba(251, 113, 133, 0.3);
  }
  50% {
    box-shadow: 0 0 24px rgba(251, 113, 133, 0.6);
  }
  100% {
    box-shadow: 0 0 12px rgba(251, 113, 133, 0.3);
  }
}
```

| Property | Value |
|----------|-------|
| Duration | 2000ms |
| Timing Function | ease-in-out |
| Iteration | Infinite |
| Color (High) | Rose 400 (#fb7185) |
| Color (Client with urgent task) | Based on highest urgency |

### 6.2 Task Completion Animation

```dart
// Sequence Timeline
// T+0ms:     Checkbox fills with gradient
// T+200ms:   Checkmark scales in
// T+200ms:   Text strikethrough + fade
// T+600ms:   Task slides right + fades out
// T+900ms:   Next task slides in from left
```

**Checkbox Fill**:
| Property | Value |
|----------|-------|
| Duration | 200ms |
| Easing | ease-out |
| Effect | Background gradient fills from center |

**Checkmark Scale-In**:
| Property | Value |
|----------|-------|
| Duration | 150ms |
| Easing | cubic-bezier(0.34, 1.56, 0.64, 1) (spring) |
| Transform | scale(0) to scale(1) |

**Task Slide-Out**:
| Property | Value |
|----------|-------|
| Duration | 300ms |
| Easing | ease-in |
| Transform | translateX(0) to translateX(100%) |
| Opacity | 1 to 0 |

**Next Task Slide-In**:
| Property | Value |
|----------|-------|
| Duration | 300ms |
| Easing | ease-out |
| Transform | translateX(-30px) to translateX(0) |
| Opacity | 0 to 1 |

### 6.3 Section Expand/Collapse Animation

**Chevron Rotation**:
| Property | Value |
|----------|-------|
| Duration | 200ms |
| Easing | ease-out |
| Transform | rotate(-90deg) to rotate(0deg) |

**Content Reveal**:
| Property | Value |
|----------|-------|
| Duration | 300ms |
| Easing | ease-out |
| Effect | Height from 0 to auto (use ClipRect + AnimatedSize) |
| Opacity | 0 to 1 |
| Transform | translateY(-8px) to translateY(0) |

### 6.4 Modal Transitions

**Enter**:
```dart
// Backdrop
Duration: 200ms
Opacity: 0 -> 0.5
Easing: ease-out

// Modal
Duration: 300ms
Transform: translateY(100%) -> translateY(0)
Easing: cubic-bezier(0.32, 0.72, 0, 1)
```

**Exit**:
```dart
// Modal
Duration: 250ms
Transform: translateY(0) -> translateY(100%)
Easing: ease-in

// Backdrop
Duration: 200ms
Opacity: 0.5 -> 0
Easing: ease-out
```

### 6.5 Quick-Add Input Animation

**Focus**:
| Property | Value |
|----------|-------|
| Duration | 200ms |
| Border | dashed to solid, opacity increase |
| Ring | 0 to 3px spread |
| Easing | ease-out |

### 6.6 Drag and Drop Animation

**Pick Up**:
| Property | Value |
|----------|-------|
| Duration | 150ms |
| Transform | scale(1) to scale(1.02) |
| Shadow | Increases significantly |
| Easing | ease-out |

**Drop**:
| Property | Value |
|----------|-------|
| Duration | 200ms |
| Easing | cubic-bezier(0.34, 1.56, 0.64, 1) (spring) |
| Effect | Item settles into new position |

**Shuffle (other items)**:
| Property | Value |
|----------|-------|
| Duration | 200ms |
| Easing | ease-out |
| Effect | Smooth position transition |

### 6.7 Button Press Animation

**Scale Down**:
| Property | Value |
|----------|-------|
| Duration | 100ms |
| Transform | scale(0.98) |
| Easing | ease-out |

**Scale Up (release)**:
| Property | Value |
|----------|-------|
| Duration | 100ms |
| Transform | scale(1) |
| Easing | ease-out |

### 6.8 Hover States (for potential tablet/desktop)

**Task Item Hover**:
```dart
Duration: 150ms
Background: transparent -> White at 3% opacity
Easing: ease-out
```

**Button Hover**:
```dart
Duration: 200ms
Transform: scale(1.02)
Shadow: Increased glow
Easing: ease-out
```

---

## 7. Visual Design Specifications

### 7.1 Color System

#### Background Colors

| Token | Hex | RGB | Usage |
|-------|-----|-----|-------|
| `bg-primary` | #020617 | 2, 6, 23 | Main app background |
| `bg-secondary` | #0f172a | 15, 23, 42 | Section backgrounds |
| `bg-elevated` | #1e293b | 30, 41, 59 | Cards, elevated surfaces |
| `bg-gradient-end` | #0f0d1d | 15, 13, 29 | Gradient end (purple undertone) |

#### Primary Accent (Cyan-Blue)

| Token | Hex | Usage |
|-------|-----|-------|
| `cyan-300` | #67e8f9 | Text accents, glows |
| `cyan-400` | #22d3ee | Hover states |
| `cyan-500` | #06b6d4 | Primary brand, gradients |
| `blue-500` | #3b82f6 | Hover states |
| `blue-600` | #2563eb | Gradient end |

#### Secondary Accent (Violet-Purple)

| Token | Hex | Usage |
|-------|-----|-------|
| `violet-400` | #a78bfa | Light accents |
| `violet-500` | #8b5cf6 | Secondary elements |
| `purple-600` | #9333ea | Gradient end |

#### Tertiary Accent (Emerald-Green)

| Token | Hex | Usage |
|-------|-----|-------|
| `emerald-400` | #34d399 | Success indicators |
| `emerald-500` | #10b981 | Complete actions |
| `green-600` | #16a34a | Gradient end |

#### Status Colors

| Token | Hex | Usage |
|-------|-----|-------|
| `amber-400` | #fbbf24 | Medium urgency |
| `amber-500` | #f59e0b | Medium urgency backgrounds |
| `rose-400` | #fb7185 | High urgency, delete |
| `rose-500` | #f43f5e | High urgency backgrounds |

#### Text Colors

| Token | Hex | Opacity | Usage |
|-------|-----|---------|-------|
| `text-primary` | #ffffff | 95% | Headings, important text |
| `text-secondary` | #cbd5e1 | 90% | Body text |
| `text-muted` | #94a3b8 | 100% | Secondary, placeholders |
| `text-disabled` | #ffffff | 40% | Disabled states |

#### Border Colors

| State | Color | Opacity |
|-------|-------|---------|
| Default | White | 8-10% |
| Hover | White | 15-20% |
| Focus | Cyan 500 | 50% |
| Active | Cyan 400 | 60% |

### 7.2 Typography Scale

#### Font Family
```dart
fontFamily: [
  'SF Pro Display',  // iOS
  'Roboto',          // Android
  '-apple-system',
  'BlinkMacSystemFont',
  'sans-serif',
]
```

#### Type Scale

| Token | Size | Weight | Line Height | Letter Spacing | Usage |
|-------|------|--------|-------------|----------------|-------|
| `heading-1` | 24px | 600 | 1.2 | -0.02em | App title |
| `heading-2` | 20px | 600 | 1.2 | -0.01em | Section titles |
| `heading-3` | 18px | 600 | 1.3 | 0 | Modal titles |
| `body-lg` | 16px | 400 | 1.5 | 0 | Primary body |
| `body-md` | 15px | 400 | 1.5 | 0 | Task text |
| `body-sm` | 14px | 400 | 1.4 | 0 | Secondary text |
| `label` | 12px | 600 | 1.2 | 0.05em | Labels, badges |
| `caption` | 11px | 500 | 1.2 | 0.02em | Small captions |

### 7.3 Spacing System

Base unit: 4px

| Token | Value | Usage |
|-------|-------|-------|
| `space-1` | 4px | Minimal spacing |
| `space-2` | 8px | Tight spacing |
| `space-3` | 12px | Default element spacing |
| `space-4` | 16px | Section padding |
| `space-5` | 20px | Container padding |
| `space-6` | 24px | Large gaps |
| `space-8` | 32px | Section gaps |
| `space-10` | 40px | Major section spacing |
| `space-12` | 48px | Screen padding |

### 7.4 Border Radius

| Token | Value | Usage |
|-------|-------|-------|
| `radius-sm` | 6px | Buttons, small elements |
| `radius-md` | 8px | Inputs, badges |
| `radius-lg` | 12px | Cards, task items |
| `radius-xl` | 16px | Section containers |
| `radius-2xl` | 24px | Modals |
| `radius-full` | 9999px | Pills, circular |

### 7.5 Shadows and Glows

#### Elevation Shadows

```dart
// Subtle (cards, sections)
boxShadow: [
  BoxShadow(
    color: Colors.black.withOpacity(0.2),
    blurRadius: 8,
    offset: Offset(0, 2),
  ),
]

// Medium (modals, dropdowns)
boxShadow: [
  BoxShadow(
    color: Colors.black.withOpacity(0.3),
    blurRadius: 16,
    offset: Offset(0, 4),
  ),
]

// Heavy (floating elements, drag items)
boxShadow: [
  BoxShadow(
    color: Colors.black.withOpacity(0.4),
    blurRadius: 24,
    offset: Offset(0, 8),
  ),
]
```

#### Glow Effects

```dart
// Cyan glow (primary actions)
boxShadow: [
  BoxShadow(
    color: Color(0x06b6d4).withOpacity(0.3),
    blurRadius: 20,
    spreadRadius: 0,
  ),
]

// Emerald glow (success/complete)
boxShadow: [
  BoxShadow(
    color: Color(0x10b981).withOpacity(0.3),
    blurRadius: 20,
    spreadRadius: 0,
  ),
]

// Rose glow (urgency pulse)
boxShadow: [
  BoxShadow(
    color: Color(0xfb7185).withOpacity(0.4),
    blurRadius: 24,
    spreadRadius: 0,
  ),
]
```

### 7.6 Background Implementation

#### App Background Gradient

```dart
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF020617), // Slate 950
        Color(0xFF0f172a), // Slate 900
        Color(0xFF0f0d1d), // Indigo 950
      ],
      stops: [0.0, 0.5, 1.0],
    ),
  ),
)
```

#### Grid Pattern Overlay (Optional)

```dart
// Grid lines: 64px spacing, 1px width, Slate 800 at 20%
CustomPaint(
  painter: GridPainter(
    gridSize: 64,
    lineWidth: 1,
    color: Color(0xFF1e293b).withOpacity(0.2),
  ),
)
```

#### Ambient Glow Orbs (Optional - for premium feel)

```dart
// Top-left cyan orb
Positioned(
  top: -100,
  left: -100,
  child: Container(
    width: 300,
    height: 300,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [
          Color(0xFF06b6d4).withOpacity(0.15),
          Colors.transparent,
        ],
      ),
    ),
  ),
)
```

### 7.7 Glassmorphism Implementation

```dart
ClipRRect(
  borderRadius: BorderRadius.circular(16),
  child: BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
    ),
  ),
)
```

---

## 8. Edge Cases & Empty States

### 8.1 Empty Project Section

When a project has no tasks.

#### Visual

```
+--------------------------------------------------+
|  [v] Liberty Tech                           [+]  |
+--------------------------------------------------+
|                                                   |
|              [Illustration: Empty box]            |
|                                                   |
|               No tasks here yet                   |
|           Tap + to add your first task            |
|                                                   |
|  [    + Add task...                           ]   |
|                                                   |
+--------------------------------------------------+
```

#### Specifications

| Element | Specification |
|---------|---------------|
| Illustration | Simple line illustration, 64px, Slate 600 |
| Title | "No tasks here yet", 15px, Medium, Slate 400 |
| Subtitle | "Tap + to add your first task", 13px, Slate 500 |
| Spacing | 16px between elements |
| Container Padding | 32px vertical |

### 8.2 Empty Clients Section

When no clients are added.

```
+--------------------------------------------------+
|  [v] Clients                                      |
+--------------------------------------------------+
|                                                   |
|              [Illustration: People]               |
|                                                   |
|               No clients yet                      |
|      Client tasks will appear here when           |
|      you link tasks to clients                    |
|                                                   |
+--------------------------------------------------+
```

### 8.3 All Tasks Completed (Project Section)

When all tasks in a project are done.

```
+--------------------------------------------------+
|  [v] Liberty Tech                           [+]  |
+--------------------------------------------------+
|                                                   |
|              [Checkmark Circle Icon]              |
|                                                   |
|               All caught up!                      |
|            No pending tasks                       |
|                                                   |
|  [    + Add task...                           ]   |
|                                                   |
+--------------------------------------------------+
```

| Element | Specification |
|---------|---------------|
| Icon | Checkmark in circle, 48px, Emerald 400 |
| Title | "All caught up!", 15px, Medium, Emerald 400 |
| Subtitle | "No pending tasks", 13px, Slate 500 |

### 8.4 Client with No Tasks (Modal)

```
+--------------------------------------------------+
|                                                   |
|                  [Drag Handle]                    |
|                                                   |
|  [Avatar]  Client Name                       [X]  |
|                                                   |
+--------------------------------------------------+
|                                                   |
|              [Illustration: Clipboard]            |
|                                                   |
|          No tasks for this client                 |
|                                                   |
|  [        + Add task for Client Name          ]   |
|                                                   |
+--------------------------------------------------+
```

### 8.5 Task with No Subtasks (Modal)

The subtasks section should still be visible but show an empty state.

```
+--------------------------------------------+
|  SUBTASKS (0)                              |
+--------------------------------------------+
|                                            |
|  No subtasks yet                           |
|                                            |
|  [    + Add subtask...                 ]   |
|                                            |
+--------------------------------------------+
```

### 8.6 Network Error State

If data fails to load or sync.

```
+--------------------------------------------------+
|                                                   |
|              [Cloud with X icon]                  |
|                                                   |
|            Couldn't load tasks                    |
|     Check your connection and try again           |
|                                                   |
|              [  Retry  ]                          |
|                                                   |
+--------------------------------------------------+
```

| Element | Specification |
|---------|---------------|
| Icon | Cloud with X, 48px, Slate 500 |
| Title | 16px, Medium, White |
| Subtitle | 14px, Slate 400 |
| Button | Ghost style, "Retry" |

### 8.7 Loading States

#### Initial App Load

```
+--------------------------------------------------+
|                                                   |
|                                                   |
|              [LibertyTask Logo]                   |
|                                                   |
|              [Loading spinner]                    |
|                                                   |
|                                                   |
+--------------------------------------------------+
```

- Logo: Glowing text animation
- Spinner: Cyan colored, 24px, rotating

#### Section Loading (if data loads per section)

```
+--------------------------------------------------+
|  [v] Liberty Tech                           [+]  |
+--------------------------------------------------+
|                                                   |
|  [Shimmer placeholder]                           |
|  [Shimmer placeholder]                           |
|  [Shimmer placeholder]                           |
|                                                   |
+--------------------------------------------------+
```

Shimmer specifications:
- Background: Slate 800 at 30%
- Shimmer highlight: White at 10%
- Animation: Left to right sweep, 1500ms, infinite
- Height: Match task item height (52px)
- Border radius: 12px

### 8.8 Maximum Tasks Warning (Planning Mode)

If a section has a very large number of tasks (performance consideration).

| Threshold | Behavior |
|-----------|----------|
| > 50 tasks | Show "Load more" button after first 50 |
| > 100 tasks | Show warning about performance |

### 8.9 Long Task Titles

```
+--------------------------------------------------+
|  [ ] This is a very long task title that needs   |
|      to wrap to multiple lines but maximum...    |
+--------------------------------------------------+
```

- Max lines: 2
- Overflow: Ellipsis
- Full title visible in Task Modal

### 8.10 Quick Offline Mode

If device goes offline while using app:

1. Continue allowing local operations (add, complete, reorder)
2. Show subtle offline indicator in header
3. Queue changes for sync when connection restored
4. Do NOT show disruptive modals

```
+--------------------------------------------------+
|  LibertyTask  [Offline icon]    [Planning Mode]  |
+--------------------------------------------------+
```

Offline icon: Cloud with slash, 16px, Amber 400

---

## 9. Accessibility Considerations

### 9.1 Touch Targets

All interactive elements must meet minimum touch target sizes.

| Element | Minimum Size | Actual Size |
|---------|--------------|-------------|
| Task checkbox | 44px x 44px | 48px x 48px (including padding) |
| Task item (tappable area) | 44px height | 52px height |
| Section header | 44px height | 56px height |
| Quick-add button | 44px x 44px | 44px x 44px |
| Modal close button | 44px x 44px | 44px x 44px |
| Urgency indicator | 44px x 44px | 44px x 44px (tap area larger than visual) |

### 9.2 Color Contrast

All text must meet WCAG AA standards (4.5:1 for normal text, 3:1 for large text).

| Text Type | Foreground | Background | Contrast Ratio |
|-----------|------------|------------|----------------|
| Primary text | White 95% | Slate 950 | 15.2:1 |
| Secondary text | Slate 300 | Slate 950 | 7.8:1 |
| Muted text | Slate 400 | Slate 950 | 5.1:1 |
| Urgent badge | Rose 400 | Rose 500 at 20% | 4.6:1 |

### 9.3 Screen Reader Support

#### Semantic Labels

```dart
// Task item
Semantics(
  label: 'Task: ${task.title}. Priority: ${task.urgency}. ${task.isCompleted ? "Completed" : "Not completed"}',
  button: true,
  child: TaskItem(...),
)

// Checkbox
Semantics(
  label: task.isCompleted ? 'Mark as not complete' : 'Mark as complete',
  button: true,
  child: Checkbox(...),
)

// Section header
Semantics(
  label: '${section.name} section. ${section.isExpanded ? "Expanded" : "Collapsed"}. ${tasks.length} tasks.',
  button: true,
  child: SectionHeader(...),
)

// Client item
Semantics(
  label: 'Client: ${client.name}. ${client.hasUrgentTasks ? "Has urgent tasks" : ""}. Tap to view tasks.',
  button: true,
  child: ClientItem(...),
)
```

#### Focus Order

1. Header (app title, planning mode button)
2. First section header
3. Tasks within section (if expanded)
4. Quick-add input
5. Next section header
6. Continue pattern...

#### Announcements

```dart
// When task completed
SemanticsService.announce('Task completed. Next task: ${nextTask.title}');

// When section expanded
SemanticsService.announce('${section.name} expanded. ${tasks.length} tasks.');

// When task added
SemanticsService.announce('Task added: ${task.title}');
```

### 9.4 Motion Sensitivity

Respect user's reduced motion preferences.

```dart
final reduceMotion = MediaQuery.of(context).disableAnimations;

Duration get animationDuration => reduceMotion ? Duration.zero : Duration(milliseconds: 300);
```

When reduced motion is enabled:
- Replace sliding animations with fades
- Disable pulse glow animation (static glow instead)
- Instant state changes where animations were used

### 9.5 Dynamic Type Support

Support iOS Dynamic Type and Android font scaling.

| Text Type | Min Size | Default Size | Max Size |
|-----------|----------|--------------|----------|
| Heading | 18px | 24px | 32px |
| Body | 12px | 15px | 21px |
| Caption | 10px | 12px | 16px |

```dart
Text(
  'Task title',
  style: TextStyle(
    fontSize: 15,
  ),
  textScaleFactor: MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.4),
)
```

### 9.6 Haptic Feedback

Provide haptic feedback for key interactions (can be disabled in settings).

| Interaction | Haptic Type |
|-------------|-------------|
| Task completed | Light impact |
| Drag started | Medium impact |
| Drag dropped | Medium impact |
| Error occurred | Error pattern |
| Button press | Light impact |

```dart
HapticFeedback.lightImpact();    // Light tap
HapticFeedback.mediumImpact();   // Standard feedback
HapticFeedback.heavyImpact();    // Strong feedback
HapticFeedback.selectionClick(); // Selection change
```

### 9.7 Keyboard Navigation (Tablet/Desktop)

For potential tablet use with external keyboard.

| Key | Action |
|-----|--------|
| Tab | Move to next focusable element |
| Shift+Tab | Move to previous element |
| Space/Enter | Activate focused element |
| Escape | Close modal, cancel action |
| Arrow Up/Down | Navigate within list |

---

## 10. Technical Implementation Notes

### 10.1 State Management Recommendations

**Recommended**: Riverpod or BLoC

```dart
// Example state structure
class AppState {
  List<Project> projects;
  bool isPlanningMode;
  String? activeModalTaskId;
  String? activeClientId;
  bool isOffline;
  Map<String, bool> expandedSections;
}

class Project {
  String id;
  String name;
  int order;
  List<Task> tasks;
}

class Task {
  String id;
  String projectId;
  String title;
  UrgencyLevel urgency;
  int order;
  bool isCompleted;
  DateTime? completedAt;
  List<Subtask> subtasks;
  String? clientId;
}
```

### 10.2 Data Persistence

**Local Storage**:
- Use Hive or Isar for local database
- Store all data locally first (offline-first)
- Sync with backend when available

**Schema**:
```dart
@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String projectId;
  @HiveField(2) String title;
  @HiveField(3) int urgency; // 0=low, 1=medium, 2=high
  @HiveField(4) int order;
  @HiveField(5) bool isCompleted;
  @HiveField(6) DateTime? completedAt;
  @HiveField(7) List<SubtaskModel> subtasks;
  @HiveField(8) String? clientId;
  @HiveField(9) DateTime createdAt;
  @HiveField(10) DateTime updatedAt;
}
```

### 10.3 Performance Considerations

#### List Virtualization

For Planning Mode with many tasks:
```dart
ListView.builder(
  itemCount: tasks.length,
  itemBuilder: (context, index) => TaskItem(task: tasks[index]),
  // Only builds visible items
)
```

#### Avoid Rebuilding

```dart
// Use const constructors where possible
const TaskItem(task: task);

// Memoize expensive computations
final visibleTasks = useMemoized(
  () => filterAndSortTasks(allTasks),
  [allTasks],
);
```

#### Image Caching

If client avatars are images:
```dart
CachedNetworkImage(
  imageUrl: client.avatarUrl,
  placeholder: (context, url) => ShimmerPlaceholder(),
  errorWidget: (context, url, error) => InitialAvatar(client.name),
)
```

### 10.4 Animation Implementation

#### Reusable Animated Task Item

```dart
class AnimatedTaskItem extends StatelessWidget {
  final Task task;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(-0.3, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      )),
      child: FadeTransition(
        opacity: animation,
        child: TaskItem(task: task),
      ),
    );
  }
}
```

#### Urgency Pulse Animation

```dart
class PulsingGlow extends StatefulWidget {
  @override
  _PulsingGlowState createState() => _PulsingGlowState();
}

class _PulsingGlowState extends State<PulsingGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(_glowAnimation.value),
                blurRadius: 24,
              ),
            ],
          ),
          child: child,
        );
      },
      child: UrgencyBadge(),
    );
  }
}
```

### 10.5 Gesture Implementation

#### Drag and Drop

```dart
ReorderableListView.builder(
  itemCount: tasks.length,
  onReorder: (oldIndex, newIndex) {
    // Update order in state
    ref.read(tasksProvider.notifier).reorder(oldIndex, newIndex);
  },
  proxyDecorator: (child, index, animation) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final scale = Tween<double>(begin: 1, end: 1.02)
            .evaluate(animation);
        return Transform.scale(scale: scale, child: child);
      },
      child: child,
    );
  },
  itemBuilder: (context, index) => TaskItem(
    key: Key(tasks[index].id),
    task: tasks[index],
  ),
)
```

#### Swipe to Dismiss (Alternative gesture)

```dart
Dismissible(
  key: Key(task.id),
  direction: DismissDirection.endToStart,
  confirmDismiss: (direction) async {
    // Show confirmation
    return await showDeleteConfirmation(context);
  },
  onDismissed: (direction) {
    ref.read(tasksProvider.notifier).delete(task.id);
  },
  background: DeleteBackground(),
  child: TaskItem(task: task),
)
```

### 10.6 Platform-Specific Considerations

#### iOS Specifics

```dart
// Use Cupertino widgets where appropriate
CupertinoSwitch()
CupertinoActivityIndicator()

// Respect safe areas
SafeArea(
  bottom: true,
  child: Content(),
)

// iOS-style scroll physics
BouncingScrollPhysics()
```

#### Android Specifics

```dart
// Material ripple effects
InkWell(
  onTap: () {},
  child: TaskItem(),
)

// Android back button handling
WillPopScope(
  onWillPop: () async {
    if (isModalOpen) {
      closeModal();
      return false;
    }
    return true;
  },
  child: Content(),
)
```

### 10.7 Testing Checklist

#### Unit Tests
- [ ] Task filtering logic (show only 1-3 based on urgency)
- [ ] Order calculation after reorder
- [ ] Client task aggregation
- [ ] Urgency level sorting

#### Widget Tests
- [ ] Task item renders correctly in all states
- [ ] Section expands/collapses
- [ ] Modal opens and closes
- [ ] Animations trigger correctly

#### Integration Tests
- [ ] Complete task flow (add -> view -> complete)
- [ ] Planning mode drag and drop
- [ ] Client modal shows correct tasks
- [ ] Offline mode behavior

#### Accessibility Tests
- [ ] Screen reader navigation
- [ ] Touch target sizes
- [ ] Color contrast
- [ ] Dynamic type scaling

---

## Appendix A: Component Quick Reference

### Colors Quick Reference

```dart
class AppColors {
  // Backgrounds
  static const bgPrimary = Color(0xFF020617);
  static const bgSecondary = Color(0xFF0f172a);
  static const bgElevated = Color(0xFF1e293b);

  // Cyan (Primary)
  static const cyan300 = Color(0xFF67e8f9);
  static const cyan400 = Color(0xFF22d3ee);
  static const cyan500 = Color(0xFF06b6d4);
  static const blue600 = Color(0xFF2563eb);

  // Emerald (Success)
  static const emerald400 = Color(0xFF34d399);
  static const emerald500 = Color(0xFF10b981);

  // Status
  static const amber400 = Color(0xFFfbbf24);
  static const rose400 = Color(0xFFfb7185);

  // Text
  static const textPrimary = Color(0xFFF2F2F2); // White 95%
  static const textSecondary = Color(0xFFcbd5e1);
  static const textMuted = Color(0xFF94a3b8);

  // Borders
  static Color borderDefault = Colors.white.withOpacity(0.1);
  static Color borderHover = Colors.white.withOpacity(0.2);
}
```

### Spacing Quick Reference

```dart
class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}
```

### Border Radius Quick Reference

```dart
class AppRadius {
  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 16.0;
  static const xxl = 24.0;
}
```

---

## Appendix B: Screen Size Considerations

| Device Category | Width Range | Adjustments |
|-----------------|-------------|-------------|
| Small phones | < 360px | Reduce horizontal padding to 12px |
| Standard phones | 360-414px | Default specifications |
| Large phones | 414-428px | Default specifications |
| Small tablets | 600-768px | Consider 2-column layout |
| Tablets | > 768px | Sidebar navigation possible |

For MVP, focus on standard phones (360-414px width).

---

## Appendix C: Project Section Order Rationale

| Order | Section | Rationale |
|-------|---------|-----------|
| 1 | Liberty Tech | Primary business, most frequent use |
| 2 | Spec Liberty | Active product development |
| 3 | Liberty Syria City | Vision project, regular planning |
| 4 | Clients | Needs constant visibility |
| 5 | Personal | Personal tasks, lower frequency |
| 6 | Go to Qatar | Goal-oriented, periodic review |

This order reflects the frequency and priority of Anas's work based on his profile.

---

## Document Changelog

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | January 2026 | Initial comprehensive specification |

---

**End of Specification Document**

*This document provides complete specifications for implementing LibertyTask. For questions or clarifications, refer to the Liberty Tech UI_REQUIREMENTS.md design system documentation.*
