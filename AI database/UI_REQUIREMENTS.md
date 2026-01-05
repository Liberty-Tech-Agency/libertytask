# Liberty Tech UI Design Requirements

This document defines the visual design system for Liberty Tech. Follow these requirements to create UI components that match the Liberty Tech aesthetic.

---

## Design Philosophy

Liberty Tech uses a **premium dark-themed design** with the following principles:

- **Dark and sophisticated**: Deep slate backgrounds with vibrant accent colors
- **Glowing and ethereal**: Soft glows and blur effects create depth and premium feel
- **Glassmorphism**: Transparent overlays with backdrop blur for modern aesthetics
- **Generous whitespace**: Breathing room between elements, never cramped
- **Subtle animations**: Floating elements and smooth transitions for polish
- **High contrast accents**: Vibrant cyan, violet, and emerald against dark backgrounds

---

## Color Palette

### Background Colors

| Name | Hex Code | Usage |
|------|----------|-------|
| Slate 950 | #020617 | Primary background, deepest dark |
| Slate 900 | #0f172a | Secondary background, slightly lighter |
| Indigo 950 | #0f0d1d | Gradient end color, adds purple undertone |
| Slate 800 | #1e293b | Grid pattern lines, subtle elements |

### Primary Accent Colors (Cyan-Blue)

| Name | Hex Code | Usage |
|------|----------|-------|
| Cyan 500 | #06b6d4 | Primary gradient start, main brand color |
| Cyan 400 | #22d3ee | Lighter cyan for hovers |
| Cyan 300 | #67e8f9 | Text accents, glow effects |
| Blue 600 | #2563eb | Primary gradient end |
| Blue 500 | #3b82f6 | Hover states |
| Blue 300 | #93c5fd | Text gradients |

### Secondary Accent Colors (Violet-Purple)

| Name | Hex Code | Usage |
|------|----------|-------|
| Violet 500 | #8b5cf6 | Secondary gradient start |
| Violet 400 | #a78bfa | Lighter violet accents |
| Violet 300 | #c4b5fd | Text gradients |
| Purple 600 | #9333ea | Secondary gradient end |

### Tertiary Accent Colors (Emerald-Green)

| Name | Hex Code | Usage |
|------|----------|-------|
| Emerald 500 | #10b981 | Success states, tertiary gradient start |
| Emerald 400 | #34d399 | Indicators, accents |
| Green 600 | #16a34a | Tertiary gradient end |

### Text Colors

| Description | Color | Opacity |
|-------------|-------|---------|
| Primary text (headings) | White | 95% |
| Body text | Slate 300 (#cbd5e1) | 90% |
| Muted text | Slate 400 (#94a3b8) | 100% |
| Disabled/subtle text | White | 40-50% |
| Labels and badges | White | 80% |

### Border Colors

| State | Color |
|-------|-------|
| Default | White at 10% opacity |
| Hover | White at 20% opacity |
| Focus | Ring color with 50% opacity |
| Colored borders | Accent color at 40-60% opacity |

---

## Typography

### Font Family
Use the system font stack (no custom fonts required):
- Sans-serif system fonts
- -apple-system, BlinkMacSystemFont, Segoe UI, Roboto, Oxygen, Ubuntu

### Heading Sizes (Responsive)

| Level | Mobile | Tablet | Desktop | Weight | Tracking |
|-------|--------|--------|---------|--------|----------|
| Hero/H1 | 3rem (48px) | 3.75rem (60px) | 4.5rem (72px) | Semibold (600) | Tight (-0.025em) |
| H2 | 2.25rem (36px) | 3rem (48px) | 3.75rem (60px) | Semibold (600) | Tight |
| H3 | 1.25rem (20px) | 1.5rem (24px) | 1.5rem (24px) | Bold (700) | Normal |
| Subtitle | 1.25rem (20px) | 1.5rem (24px) | 1.5rem (24px) | Light (300) | Normal |

### Body Text

| Type | Size | Weight | Line Height |
|------|------|--------|-------------|
| Large body | 1.125rem (18px) | Normal (400) | Relaxed (1.625) |
| Regular body | 1rem (16px) | Normal (400) | Relaxed (1.625) |
| Small/Labels | 0.875rem (14px) | Medium (500) | Normal (1.5) |

### Text Styling Rules
- Headings use tight line height (1.1)
- Body text uses relaxed line height (1.625) for readability
- Labels often use uppercase with wider letter-spacing (0.05em)
- Never use regular weight for headings

---

## Backgrounds

### Section Background
Every section uses this layered background:
1. **Base gradient**: Diagonal gradient from Slate 950 through Slate 900 to Indigo 950
2. **Grid pattern overlay**: 4rem grid lines in Slate 800 at 20% opacity
3. **Glow orbs**: Large blurred circles positioned strategically

### Grid Pattern
- Line color: Slate 800 (#1e293b)
- Grid size: 4rem x 4rem (64px x 64px)
- Opacity: 20%
- Pattern: Horizontal and vertical lines, 1px width

### Glow Orbs
Place 2-3 large circular gradients in the background:
- **Top-left orb**: Cyan to Blue gradient, 24rem (384px) diameter, blur-3xl (64px), 15% opacity
- **Bottom-right orb**: Violet to Purple gradient, 24rem diameter, blur-3xl, 15% opacity
- **Center orb**: Very large (50rem/800px), Cyan via Blue to transparent, blur-2xl, 5% opacity

### Floating Decorative Lines
Small vertical lines scattered around edges:
- Width: 1px (0.25rem)
- Height: 1.5rem to 3rem
- Color: Gradient from accent color at 60% opacity to transparent
- Opacity: 60%
- Colors used: Cyan, Violet, Blue, Emerald

---

## Glowing Effects

### Text Glow (for Hero/Brand Text)
Create a multi-layer glow effect on important headings:

1. **Base text**: White with cyan tint gradient, text rendered normally
2. **Drop shadow**: 20px spread in cyan (rgb 6, 182, 212) at 60% opacity
3. **First blur layer**: Same gradient text with blur-sm (4px), 60-80% opacity
4. **Second blur layer**: Same gradient with blur-md (8px), 40-50% opacity
5. **Third blur layer**: Same gradient with blur-lg (12px), 20-30% opacity

Text gradient for glowing headings: White via Cyan 100 to White

### Element Glow (Cards, Buttons)
On hover, elements gain a colored glow:
- **Inner glow**: Gradient overlay at 5% opacity
- **Outer glow**: Larger blur (blur-xl, 24px) at 20% opacity extending beyond element
- Shadow with colored tint (e.g., shadow-cyan-500/20)

### Button Glow
Primary buttons have persistent subtle glow:
- Base shadow: Large shadow with cyan at 20% opacity
- Hover shadow: Increased to 30-40% opacity

---

## Components

### Sections

**Container Structure:**
- Full viewport height minimum (min-height: 100vh)
- Centered content with horizontal padding: 1.5rem (24px)
- Vertical padding: 6rem (96px) for content area
- Maximum content width: 80rem (1280px), centered
- Overflow hidden to contain decorative elements
- Flex container centered vertically

**Section Header Pattern:**
- Badge at top (optional)
- Main heading
- Subtitle/description below
- Bottom margin of 5rem (80px) before content
- All text centered

---

### Navigation

**Container:**
- Fixed position at top
- Full width
- Height: 4rem (64px)
- Background: Slate 950 at 80% opacity with backdrop blur-xl
- Bottom border: White at 10% opacity

**Logo:**
- Gradient text: Cyan 300 to Blue 300
- Font weight: Bold
- Size: 1.25rem (20px)
- Hover: Lighter gradient (Cyan 200 to Blue 200)

**Navigation Links:**
- Color: Slate 300
- Hover: Cyan 300
- Font weight: Medium (500)
- Spacing between items: 2rem (32px)
- Transition: 300ms

**Mobile Menu:**
- Hamburger icon when collapsed
- Dropdown panel with border-top
- Full-width touch targets (padding: 0.5rem vertical, 1rem horizontal)
- Animated expand/collapse (max-height transition)

---

### Buttons

#### Primary Button (Call-to-Action)
- Background: Gradient from Cyan 500 to Blue 600
- Text: White
- Padding: 1.5rem horizontal, 1rem vertical (for large), 1rem horizontal, 0.5rem vertical (default)
- Border radius: 0.75rem (12px) for large, 0.375rem (6px) for default
- Shadow: Large shadow with Cyan 500 at 20% opacity
- Hover:
  - Gradient shifts to Cyan 400 to Blue 500
  - Scale to 102%
  - Shadow increases to 30% opacity
- Include shine effect: Gradient sweep from left to right on hover

#### Secondary/Outline Button
- Background: Transparent or White at 5% opacity
- Border: Emerald 400 at 40% opacity
- Text: Emerald 400
- Backdrop blur applied
- Hover:
  - Background: Emerald 400 at 10% opacity
  - Border: Emerald 400 at 60% opacity
  - Add subtle shadow

#### Ghost Button
- Background: Transparent
- Text: Slate 300
- Hover:
  - Background: White at 10% opacity
  - Text: White

#### Icon Button
- Size: 2.25rem x 2.25rem (36px) for default, 2rem (32px) for small
- Padding: 0.5rem
- Border radius: 0.5rem (8px)
- For colored icon buttons (e.g., WhatsApp): Background with accent color at 20% opacity

#### Button Sizes
| Size | Height | Padding H | Font Size | Border Radius |
|------|--------|-----------|-----------|---------------|
| Small | 2rem | 0.75rem | 0.875rem | 0.375rem |
| Default | 2.25rem | 1rem | 0.875rem | 0.375rem |
| Large | 2.5rem | 1.5rem | 1.125rem | 0.75rem |
| Extra Large (CTA) | 3rem | 2rem | 1.125rem | 0.75rem |

---

### Cards / Containers

**Base Card:**
- Background: White at 2% opacity (nearly transparent)
- Backdrop blur: blur-xl (24px)
- Border: White at 10% opacity
- Border radius: 1rem (16px) or larger (1.5rem for prominent cards)
- Padding: 2.5rem (40px)

**Card Hover Effects:**
- Border: White at 20% opacity
- Scale: 105% transform
- Glow overlay: Gradient at 5% opacity inside card
- Outer glow: Blur-xl gradient at 20% opacity extending beyond

**Card Content Structure:**
- Icon/visual at top with margin-bottom 2.5rem
- Title with margin-bottom 2rem
- Description with margin-bottom 2.5rem
- Additional content (outcomes, details)

**Icon Container in Cards:**
- Size: 6rem x 6rem (96px)
- Border radius: 1.5rem (24px)
- Background: Gradient matching card theme
- Inner icon: 3rem (48px)
- Add glow on hover

---

### Badges / Pills

**Default Badge:**
- Background: White at 5% opacity
- Border: White at 10% opacity
- Border radius: Full (9999px) for pill shape
- Padding: 0.5rem vertical, 1rem horizontal
- Backdrop blur: blur-sm

**Badge Content:**
- Optional icon (1rem size) in accent color (Cyan 400)
- Text: 0.875rem, medium weight, White at 80% opacity
- Icon and text spaced with 0.5rem gap

**Hover State:**
- Background: White at 10% opacity

---

### Titles / Headings

**Hero/Brand Title:**
- Apply multi-layer glow effect
- Gradient: White via Cyan 100 to White
- Letter spacing: Tight
- All caps for brand name

**Section Titles:**
- Two-part structure:
  1. First line: White at 95% opacity
  2. Second line: Gradient from Cyan 300 via Blue 300 to Violet 300
- Apply glow to gradient portion

**Card Titles:**
- Color: White
- Hover: Cyan 300
- Size: 1.25-1.5rem
- Weight: Bold
- Transition on color change

---

### Body Text

**Primary Body:**
- Color: Slate 300 at 90% opacity
- Size: 1.125rem (18px)
- Line height: Relaxed (1.625)
- Weight: Light (300) for subtitles, Normal (400) for paragraphs

**Secondary/Muted Text:**
- Color: Slate 400
- Size: 1rem (16px)

**Labels:**
- Size: 0.875rem (14px)
- Weight: Semibold (600)
- Transform: Uppercase
- Letter spacing: Wider (0.05em)
- Color: Accent colors (Cyan 400, Emerald 400)

---

### Lists

**Bullet Lists:**
- Custom bullet: Colored circle (0.75rem / 12px diameter)
- Bullet colors: Emerald 400 or Cyan 400
- Spacing between items: 2rem (32px)
- Bullet aligned with first line of text
- Text indented after bullet

**List Item Structure:**
- Bullet/indicator
- Label (small, uppercase, accent color)
- Content text (Slate 300)

---

### Grids

**Card Grid:**
- 3 columns on desktop (1024px+)
- 1 column on mobile
- Gap: 3rem (48px)
- Maximum width: 80rem (1280px)

**Two-Column Layout:**
- 2 columns on tablet+ (768px)
- Gap: 2-3rem (32-48px)
- Items stretch to equal height

**Carousel/Slider:**
- Full-width single item display
- Navigation buttons on sides (circular, 3.5rem diameter)
- Dot indicators below
- Active dot: Wider (3rem) with gradient fill
- Inactive dots: 0.75rem circles

---

### Dropdowns

**Trigger Button:**
- Same styling as ghost/outline button
- Chevron icon that rotates 180 degrees when open
- Transition: 200ms on rotation

**Dropdown Panel:**
- Background: Slate 900 at 95% opacity
- Backdrop blur: blur-xl
- Border: White at 10% opacity
- Border radius: 0.5rem (8px)
- Shadow: Large shadow
- Margin top: 0.5rem from trigger

**Dropdown Items:**
- Padding: 0.75rem vertical, 1rem horizontal
- Text: Slate 300, medium weight
- Hover: White text, White at 10% opacity background
- Active/Selected: Cyan 500 at 20% background, Cyan 300 text
- Active indicator: Small cyan circle (0.5rem)

**Backdrop:**
- Full screen invisible overlay to capture outside clicks

---

### Form Elements

#### Text Input
- Background: White at 5% opacity or transparent
- Border: White at 15% opacity
- Border radius: 0.5rem (8px)
- Padding: 0.75rem vertical, 1rem horizontal
- Text: White
- Placeholder: Slate 400
- Focus:
  - Border: Cyan 400 at 60% opacity
  - Ring: Cyan 400 at 20% opacity, 3px width
  - No outline

#### Textarea
- Same as text input
- Minimum height: 8rem (128px)
- Resize: Vertical only

#### Checkbox
- Size: 1.25rem x 1.25rem (20px)
- Border: White at 20% opacity
- Border radius: 0.25rem (4px)
- Background: Transparent or White at 5%
- Checked:
  - Background: Gradient Cyan 500 to Blue 600
  - Checkmark: White
  - Glow: Subtle cyan shadow

#### Switch/Toggle
- Track size: 2.5rem x 1.25rem (40px x 20px)
- Track off: Slate 700 or White at 10%
- Track on: Gradient Cyan 500 to Blue 600
- Thumb: White circle, 1rem diameter
- Thumb position: Translates left/right
- Add glow when on

#### Radio Button
- Size: 1.25rem x 1.25rem (20px)
- Border: White at 20% opacity
- Border radius: Full circle
- Background: Transparent
- Selected:
  - Border: Cyan 400
  - Inner dot: Cyan 400 filled circle (0.5rem)
  - Glow: Subtle cyan

#### Select/Dropdown Input
- Same as text input styling
- Chevron icon on right
- Options panel: Same as dropdown panel above

---

### Icons

**General Rules:**
- Use line icons (not filled) for consistency
- Stroke width: 1.5-2px
- Default size: 1.25rem (20px)

**Icon Sizes:**
| Context | Size |
|---------|------|
| Inline with text | 1rem (16px) |
| Buttons | 1.25rem (20px) |
| Navigation | 1.25-1.5rem (20-24px) |
| Card icons | 3rem (48px) |
| Feature icons | 3rem in 6rem container |

**Icon Colors:**
- Inherit text color by default
- Accent color for emphasis
- White in colored containers
- Muted (Slate 400) for secondary actions

**Icon Hover Effects:**
- Scale: 105-110%
- Rotation for directional icons (arrows rotate 12 degrees)
- Translation for arrows (move in direction)

---

## Animations & Transitions

### Transition Durations
| Type | Duration |
|------|----------|
| Fast (colors, opacity) | 200ms |
| Standard (most interactions) | 300ms |
| Medium (transforms, complex) | 500ms |
| Slow (elaborate effects) | 700ms |

### Easing Functions
- Standard: ease-in-out
- Entrance: ease-out
- Exit: ease-in

### Float Animation
Elements gently bob up and down:
- Keyframes: translateY(0) -> translateY(-4px to -10px) -> translateY(0)
- Duration: 4-6 seconds
- Timing: ease-in-out
- Loop: Infinite
- Stagger delays for multiple elements

### Pulse Glow Animation
Glow elements pulse in opacity:
- Keyframes: opacity 0.3-0.4 -> opacity 0.7-0.8 -> opacity 0.3-0.4
- Duration: 3 seconds
- Timing: ease-in-out
- Loop: Infinite

### Slide In Animation
Content entering view:
- From: opacity 0, translateX(20px)
- To: opacity 1, translateX(0)
- Duration: 500ms
- Timing: ease-out

### Shine Effect (Button)
Light sweep across button:
- Gradient stripe moves from -100% to +100% translateX
- Duration: 700ms
- Triggered on hover
- Gradient: Transparent -> White at 10% -> Transparent

### Hover Transforms
- Cards: scale(1.05)
- Buttons: scale(1.02)
- Icons: scale(1.05-1.1)
- Arrows: translateX(2px) or rotate(12deg)

---

## Responsive Design

### Breakpoints
| Name | Width | Usage |
|------|-------|-------|
| Mobile | 0-639px | Single column, stacked layouts |
| Tablet | 640-767px | Two-column grids, larger text |
| Desktop | 768-1023px | Full navigation visible |
| Large Desktop | 1024px+ | Three-column grids, maximum layouts |

### Mobile Adaptations
- Navigation collapses to hamburger menu
- Grids become single column
- Heading sizes reduce by 1-2 steps
- Horizontal padding reduces to 1.5rem
- Touch targets minimum 44px
- Hide decorative floating elements

### Tablet Adaptations
- Two-column grids
- Navigation may still be collapsed or expanded
- Medium heading sizes

### Desktop Features
- Full navigation visible
- Three-column grids
- All decorative elements visible
- Maximum content widths applied

---

## Spacing System

Use consistent spacing based on 0.25rem (4px) increments:

| Token | Value | Usage |
|-------|-------|-------|
| xs | 0.5rem (8px) | Tight spacing, icon gaps |
| sm | 1rem (16px) | Small component padding |
| md | 1.5rem (24px) | Standard gaps, container padding |
| lg | 2rem (32px) | Section gaps |
| xl | 2.5rem (40px) | Card padding |
| 2xl | 3rem (48px) | Grid gaps |
| 3xl | 5rem (80px) | Section header margins |
| 4xl | 6rem (96px) | Section vertical padding |

---

## Z-Index Layers

| Layer | Z-Index | Usage |
|-------|---------|-------|
| Background effects | 0 | Glow orbs, patterns |
| Floating decorations | 5 | Lines, subtle elements |
| Content | 10 | Main content, cards |
| Navigation | 50 | Fixed header |
| Dropdowns | 50+ | Popup menus |
| Modals | 100 | Overlay dialogs |

---

## Summary Checklist

When creating UI components, ensure:

- [ ] Dark background with gradient (Slate 950 -> 900 -> Indigo 950)
- [ ] Subtle grid pattern overlay at 20% opacity
- [ ] Glassmorphism cards (backdrop blur + transparent background)
- [ ] Borders at 10% white opacity, 20% on hover
- [ ] Text glow effects on important headings
- [ ] Gradient accents (Cyan-Blue primary, Violet-Purple secondary, Emerald-Green tertiary)
- [ ] Smooth transitions (300ms standard)
- [ ] Hover states with scale transforms and glow
- [ ] Generous spacing between elements
- [ ] Responsive typography scaling
- [ ] Focus states with ring styling
- [ ] Floating animations on decorative elements
