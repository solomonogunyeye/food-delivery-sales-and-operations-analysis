# Dashboard Design Guidance

**Project**: Food Delivery Sales and Operations Analysis  
**Database**: food_delivery_analytics  
**Generated**: 2026-12-13  

---

## 1. Design Principles

### Core Principles
- **Clarity over decoration**: Every visual element must communicate business information
- **Data density over decoration**: Maximize data-ink ratio
- **Consistency**: Uniform colors, typography, spacing across all pages
- **Accessibility**: WCAG AA compliance for color contrast and text sizing
- **Responsiveness**: Works on desktop (1920px) and tablet (1024px) viewports

---

## 2. Color System

### Primary Palette
| Role | Hex | RGB | Usage |
|------|-----|-----|-------|
| Primary | #1B4F72 | (27, 79, 114) | Primary actions, headers, primary bars |
| Primary Light | #2E6B9E | (46, 107, 158) | Hover states, secondary elements |
| Primary Dark | #0F344F | (15, 52, 79) | Active states, emphasis |

### Semantic Colors
| Role | Hex | RGB | Usage |
|------|-----|-----|-------|
| Success | #10B981 | (16, 185, 129) | Completed, positive trends, success rates |
| Warning | #F59E0B | (245, 158, 11) | Pending, warnings, attention needed |
| Danger | #EF4444 | (239, 68, 68) | Failed, critical alerts, negative trends |
| Info | #3B82F6 | (59, 130, 246) | Information, secondary actions |

### Neutral Palette
| Role | Hex | Usage |
|------|-----|-------|
| White | #FFFFFF | Background, cards |
| Gray 50 | #F9FAFB | Page background |
| Gray 100 | #F3F4F6 | Card backgrounds, hover |
| Gray 200 | #E5E7EB | Borders, dividers |
| Gray 400 | #9CA3AF | Disabled text, placeholder |
| Gray 600 | #4B5563 | Secondary text |
| Gray 900 | #111827 | Primary text, headings |

### Channel Colors (Consistent Across All Pages)
| Channel | Hex | Usage |
|---------|-----|-------|
| Website | #1B4F72 | Primary brand color |
| WhatsApp | #25D366 | WhatsApp green |
| App | #3B82F6 | Blue |
| Instagram | #E1306C | Instagram pink |

---

## 2. Typography

### Font Stack
```css
font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
```

### Type Scale
| Element | Size | Weight | Line Height | Usage |
|---------|------|--------|-------------|-------|
| Display Large | 32px | 700 | 1.2 | Page titles |
| Display Medium | 24px | 600 | 1.3 | Section headers |
| Heading Large | 20px | 600 | 1.4 | Card titles, section headers |
| Heading Medium | 16px | 600 | 1.5 | Sub-section headers |
| Body Large | 16px | 400 | 1.6 | Body text |
| Body Medium | 14px | 400 | 1.6 | Standard text |
| Body Small | 12px | 400 | 1.5 | Captions, labels |
| Caption | 11px | 500 | 1.4 | Metadata, timestamps |
| Number Large | 28px | 700 | 1.2 | KPI values |
| Number Medium | 18px | 600 | 1.3 | Card metrics |
| Number Small | 14px | 500 | 1.4 | Inline metrics |

### Number Formatting
- **Currency (NGN)**: ₦{value:,.0f} (e.g., ₦662,348,687)
- **Currency Compact**: ₦{value/1M:.1f}M (e.g., ₦662.3M)
- **Percentage**: {value:.1f}% (e.g., 38.3%)
- **Large Numbers**: {value:,.0f} (e.g., 67,614)
- **Decimals**: Max 1 decimal for KPIs, 2 for rates

---

## 3. Layout & Spacing

### Grid System
- **Base Unit**: 8px
- **Container Max Width**: 1440px
- **Gutter**: 24px (3 units)
- **Card Padding**: 24px (3 units)
- **Component Gap**: 16px (2 units)

### Spacing Scale
| Token | Value | Usage |
|-------|-------|-------|
| Space 1 | 4px | Icon-text gap |
| Space 2 | 8px | Intra-component |
| Space 3 | 16px | Component padding |
| Space 4 | 24px | Card padding, section gap |
| Space 5 | 32px | Section gap |
| Space 6 | 48px | Page section gap |

### Container Widths
| Breakpoint | Max Width | Padding |
|------------|-----------|---------|
| Desktop | 1440px | 24px |
| Laptop | 1200px | 24px |
| Tablet | 1024px | 16px |
| Mobile | 100% | 16px |

---

## 4. Component Library

### Cards
```css
.card {
  background: #FFFFFF;
  border: 1px solid #E5E7EB;
  border-radius: 8px;
  padding: 24px;
  box-shadow: 0 1px 3px rgba(0,0,0,0.05);
}
.card:hover {
  box-shadow: 0 4px 12px rgba(0,0,0,0.08);
}
```

### KPI Card
```html
<div class="kpi-card">
  <div class="kpi-label">Gross Revenue</div>
  <div class="kpi-value">₦662.3M</div>
  <div class="kpi-trend positive">+38.3%</div>
  <div class="kpi-sparkline"><!-- mini chart --></div>
</div>
```

### Data Table
```css
.table {
  width: 100%;
  border-collapse: collapse;
}
.table th {
  text-align: left;
  padding: 12px 16px;
  font-weight: 600;
  color: #4B5563;
  border-bottom: 2px solid #E5E7EB;
}
.table td {
  padding: 12px 16px;
  border-bottom: 1px solid #F3F4F6;
}
.table tr:hover td {
  background-color: #F9FAFB;
}
```

### Chart Container
```css
.chart-container {
  background: #FFFFFF;
  border: 1px solid #E5E7EB;
  border-radius: 8px;
  padding: 24px;
  min-height: 300px;
}
.chart-title {
  font-size: 16px;
  font-weight: 600;
  color: #111827;
  margin-bottom: 16px;
}
.chart-subtitle {
  font-size: 12px;
  color: #6B7280;
  margin-bottom: 24px;
}
```

---

## 4. Chart Conventions

### Color Assignment for Series
| Series Index | Color | Hex |
|---|---|---|
| 1 | Primary | #1B4F72 |
| 2 | Success | #10B981 |
| 3 | Warning | #F59E0B |
| 4 | Danger | #EF4444 |
| 5 | Info | #3B82F6 |
| 6 | Purple | #8B5CF6 |
| 7 | Pink | #EC4899 |
| 8 | Orange | #F97316 |

### Chart-Specific Guidelines

#### Line Charts
- Line width: 2px
- Point markers: 4px circles, visible on hover only
- Grid lines: #E5E7EB, 1px, dashed
- Y-axis: Start at 0 for revenue/volume; auto for rates
- Tooltip: Show value, date, comparison to prior period

#### Bar Charts
- Bar width: 70% of category width
- Gap between bars: 30%
- Corner radius: 4px top corners
- Value labels: On top of bars (if space permits)

#### Stacked Bar / Area
- Order: Largest segment at bottom
- Opacity: 100% (no transparency)
- Legend: Bottom, horizontal, 12px font

#### Scatter Plot
- Point size: 6px base, scaled by 3rd variable (max 20px)
- Opacity: 0.7
- Trend line: Dashed, 1px, Gray 500

#### Heatmap
- Color scale: Viridis or custom Blue-Green
- Cell border: 1px White
- Value labels: On cells if > 20px height

### Axis & Grid
- Axis line: Hidden
- Tick labels: 12px, Gray 600
- Grid lines: Horizontal only, #E5E7EB, 1px dashed
- Y-axis: Start at 0 for counts/revenue; auto for rates/ratios
- X-axis: Time series - monthly ticks; Categorical - all labels visible

### Legend
- Position: Bottom center (horizontal) or Right (vertical)
- Item spacing: 24px horizontal, 8px vertical
- Marker: 12px circle (line) / 12px square (bar/area)
- Font: 12px, Gray 600

### Tooltip
- Background: Gray 900, 0.95 opacity
- Padding: 12px 16px
- Border radius: 8px
- Title: 13px Bold, White
- Body: 12px Regular, Gray 200
- Value: 13px Bold, White
- Arrow: 6px

---

## 5. Interaction Patterns

### Filter Bar (Top of Page)
- Height: 56px
- Background: White
- Border bottom: 1px #E5E7EB
- Filter chips: 8px padding, Gray 100 bg, Gray 600 text
- Active filter: Primary bg, White text
- Date picker: Calendar icon, 12px

### Filters Panel (Left Sidebar - Optional)
- Width: 280px
- Collapsible
- Sections: Date Range, Channels, Zones, Kitchens, Status
- Apply button: Primary, bottom

### Hover States
- Table rows: Highlight row (Gray 50)
- Chart elements: Highlight series, show tooltip
- Buttons: Primary bg → Primary Dark
- Links: Underline on hover

### Loading States
- Skeleton screens: Gray 100 → Gray 200 pulse animation
- Chart skeleton: Gray 200 blocks
- Table skeleton: Gray 100 rows

### Empty States
- Illustration: 64px Gray 300
- Title: 16px Medium, Gray 600
- Description: 14px, Gray 500
- Action button: Primary, 14px

---

## 6. Limitation Badge System

### Badge Variants
```css
.badge-blocked { background: #FEF2F2; color: #B91C1C; border: 1px solid #FECACA; }
.badge-limited { background: #FFFBEB; color: #B45309; border: 1px solid #FDE68A; }
.badge-ready { background: #ECFDF5; color: #065F46; border: 1px solid #A7F3D0; }
```

### Usage
| Badge | When to Use |
|-------|-------------|
| 🔴 BLOCKED | Analysis not possible; missing critical data |
| 🟡 LIMITED | Analysis possible with caveats |
| 🟢 READY | No significant limitations |

### Placement
- Dashboard header (global limitations)
- Chart title area (per-chart)
- Tooltip on hover (optional)

---

## 6. Responsive Behavior

| Breakpoint | Layout Changes |
|------------|----------------|
| > 1440px | Full 4-column KPI row, 2-col charts |
| 1200-1440px | 3-col KPI, stacked charts |
| 1024-1200px | 2-col KPI, stacked charts, sidebar collapse |
| 768-1024px | Single col KPI, stacked, filters top |
| < 768px | Stacked cards, bottom nav, simplified charts |

### Chart Responsiveness
- Line/Bar: Responsive width, maintain aspect ratio ~16:9
- Tables: Horizontal scroll on mobile, sticky first column
- KPI Cards: 1-col mobile, 2-col tablet, 4-col desktop

---

## 6. Export & Sharing

### Export Options
- **PNG**: 2x resolution, include limitation badges
- **PDF**: Multi-page, include limitation disclaimers
- **CSV**: Raw data, include limitation disclaimer in header
- **PDF Report**: Multi-page, cover page, table of contents

### Sharing
- Shareable link (read-only)
- Embed code (iframe, responsive)
- Scheduled email (PDF attachment)

---

## 8. Accessibility Checklist

- [ ] Color contrast ≥ 4.5:1 (text), 3:1 (UI elements)
- [ ] Focus indicators visible (2px Primary outline)
- [ ] Keyboard navigable (Tab order logical)
- [ ] ARIA labels on interactive elements
- [ ] Alt text for all charts (text summary)
- [ ] Color not sole conveyor of meaning
- [ ] Focus trap in modals
- [ ] Skip to main content link
- [ ] Reduced motion respected

---

*Dashboard Design Guidance v1.0 | Generated 2026-12-13 | Project: food-delivery-sales-and-operations-analysis*