# LibertyTask Business Rules

This document describes the core business rules and behaviors of the LibertyTask application. These rules must be maintained when modifying or adding features.

---

## 1. Task Visibility Rules

### Home Screen Visibility
The home screen uses a **focus mode** that limits visible tasks to help users focus on what's most important.

**Rule: Show only the FIRST task + all PINNED tasks**

- For each section (project-level or subcategory), only display:
  1. The **first incomplete task** (by order)
  2. Any **pinned tasks** (regardless of position)

- This applies to:
  - Project-level tasks (tasks without a subcategoryId)
  - Subcategory tasks (tasks with a subcategoryId)

**Example:**
```
Project has 5 tasks: [Task1, Task2 (pinned), Task3, Task4 (pinned), Task5]
Home shows: [Task1, Task2, Task4]  // First + pinned only
```

### Planning Mode Visibility
The planning mode shows **ALL incomplete tasks** for full visibility and reordering.

**Rule: Show all incomplete tasks**

- All incomplete tasks are visible
- Tasks can be drag-and-drop reordered
- Tasks are grouped by project-level or subcategory

---

## 2. Project Structure

### Project Hierarchy
```
Project
├── Project-level tasks (no subcategory)
├── Subcategory A
│   └── Tasks in Subcategory A
└── Subcategory B
    └── Tasks in Subcategory B
```

### Project Properties
- **name**: Display name
- **color**: Accent color for header styling
- **order**: Position in the project list
- **isExpanded**: Whether the section is collapsed or expanded
- **type**: `standard` or `clients` (special section)
- **subcategories**: List of subcategories (can be empty)
- **tasks**: All tasks belonging to this project

### Subcategory Properties
- **name**: Display name
- **order**: Position within the parent project
- **projectId**: Reference to parent project

### Subcategory Colors
Subcategory colors are **derived from the parent project color**:
- Lighter background
- Same hue family as parent
- Generated using `AppColors.deriveSubcategoryColors(projectColor)`

---

## 3. Task Organization

### Task Placement
- Tasks can exist at **project level** (subcategoryId = null)
- Tasks can exist in a **subcategory** (subcategoryId = subcategory.id)
- When a subcategory is deleted, its tasks move to project level

### Task Order
- Tasks have an `order` field for positioning
- Order is maintained separately per group (project-level or subcategory)
- Drag-and-drop reordering updates order values within the group

### Task Status
Tasks have three statuses:
1. `todo` - Not started
2. `inProgress` - Currently working on
3. `done` - Completed

### Task Pinning
- Tasks can be pinned using `isPinned` flag
- Pinned tasks always appear in home screen (visibility rule)
- Pin status toggles via the pin button in planning mode

---

## 4. Sections and Expansion

### Section IDs
- Projects use their `projectId` as expansion key
- Subcategories use `"subcategory:$subcategoryId"` as expansion key
- Clients section uses `"clients"` as expansion key

### Expansion State
- Each section can be expanded or collapsed independently
- Expansion state is stored in `AppStateNotifier`
- Collapsing a project does NOT affect subcategory expansion

---

## 5. CRUD Operations

### Projects
| Operation | Behavior |
|-----------|----------|
| Create | Creates project with name, color, and order at end of list |
| Update | Can change name and/or color |
| Delete | Removes project and ALL its tasks (with confirmation) |

### Subcategories
| Operation | Behavior |
|-----------|----------|
| Create | Creates subcategory with name, order at end |
| Update | Can change name only |
| Delete | Removes subcategory, moves tasks to project level |

### Tasks
| Operation | Behavior |
|-----------|----------|
| Create | Quick-add creates task with title in target section |
| Update | Can modify title, urgency, notes, subtasks, etc. |
| Delete | Removes task completely |
| Complete | Moves to done status with completedAt timestamp |
| Reorder | Updates order values within the same group |

---

## 6. Special Sections

### Clients Section
- Type: `ProjectType.clients`
- Does NOT have direct tasks
- Displays a list of clients
- Each client can have tasks linked via `clientId`

### Client Tasks
- Tasks can be linked to a client via `clientId`
- Client tasks appear in both:
  1. Their parent project
  2. The client's task list in Clients section

### Client Urgency
Clients have an urgency level that appears as a visual indicator:
- **None**: Gray dot (no urgency)
- **Medium**: Amber/yellow dot (some attention needed)
- **High**: Red pulsing dot (urgent attention needed)

Urgency is set via the client tasks modal urgency selector.

---

## 7. UI Components

### Task Count Badges
- Project headers show total incomplete task count
- Subcategory headers show subcategory's incomplete task count
- Count includes ALL incomplete tasks, not just visible ones

### Quick Add Input
Creates tasks with default settings. Available in specific locations:

**Where Quick Add IS available:**
- Planning mode (project-level and subcategories)
- Client tasks modal (for adding tasks to a specific client)

**Where Quick Add is NOT available:**
- Home screen project sections (use planning mode instead)
- Home screen subcategory sections (use planning mode instead)

### Task Completion
- When a task is marked complete, it is **deleted** (not archived)
- This keeps the task list clean and focused on active work

### Context Menus (Long Press)
- **Project header**: Edit, Add Subcategory, Delete
- **Subcategory header**: Edit, Delete

---

## 8. Providers Reference

### Visibility Providers (Home Screen)
```dart
// For projects without subcategories
visibleTasksProvider(projectId)  // First task + pinned

// For project-level tasks (in projects with subcategories)
visibleProjectLevelTasksProvider(projectId)  // First + pinned of project-level only

// For subcategory tasks
visibleSubcategoryTasksProvider((projectId, subcategoryId))  // First + pinned
```

### All Tasks Providers (Planning Mode)
```dart
// All incomplete tasks in project
allIncompleteTasksProvider(projectId)

// Project-level tasks only
projectLevelTasksProvider(projectId)

// Subcategory tasks only
subcategoryTasksProvider((projectId, subcategoryId))
```

---

## 9. Data Flow Summary

```
Home Screen
├── Project (no subcategories)
│   └── TaskList with visibleTasksProvider(projectId)
│
└── Project (with subcategories)
    ├── TaskList with visibleProjectLevelTasksProvider(projectId)
    └── SubcategorySection
        └── TaskList with visibleSubcategoryTasksProvider((projectId, subcategoryId))

Planning Screen
├── Project-level section
│   └── ReorderableTaskSection with projectLevelTasksProvider(projectId)
└── Subcategory sections
    └── ReorderableTaskSection with subcategoryTasksProvider((projectId, subcategoryId))
```

---

## 10. Key Implementation Files

| File | Purpose |
|------|---------|
| `lib/models/project.dart` | Project model with visibility methods |
| `lib/models/task.dart` | Task model with status and pinning |
| `lib/models/subcategory.dart` | Subcategory model |
| `lib/providers/projects_provider.dart` | State management and providers |
| `lib/screens/home_screen.dart` | Home screen with visibility rules |
| `lib/screens/project_planning_screen.dart` | Planning mode with all tasks |
| `lib/widgets/sections/subcategory_section.dart` | Subcategory display |
| `lib/widgets/tasks/task_list.dart` | Task list widget |

---

**Last Updated:** January 2026
