<!-- 1b34eed2-35e3-466f-93b8-90b762d85c08 df3293c2-efe7-4608-9aeb-26b61b8b6141 -->
# Audit and Fix Option Descriptions

## Problem

The text descriptions for options only highlight changes to the 4 main attributes (salary, training, manager, flexibility), but the tables show changes to 9 components. This creates confusion because:

- "Training" attribute (1.0K) affects both Tuition and Certifications components
- "Manager" attribute affects Managerial Training component  
- "Flexibility" attribute affects Flexibility component
- Users see more changes in tables than are explained in text

Example: Task 1, Option A shows "📚 Development: -$1.5K from baseline" but the table reveals:

- Tuition: -$900 (from $1,500 to $600)
- Certifications: -$600 (from $1,000 to $400)
- Managerial Training: -$2,000 (from $2,000 to $0, because manager="average")
- **Total development cuts: $3,500** (not $1,500!)

## Solution Approach

Simplify and clarify by making text descriptions match what users see in tables/charts.

## Implementation Steps

### 1. Audit Current Baseline and Mappings

**File:** `student_survey.html`

Review the baseline definition (lines 1509-1519):

- Baseline has Managerial Training=$2,000 (but this should only apply when manager="good")
- Current baseline assumes manager="good" but choice sets use manager="average" as baseline

**Action:** Determine if baseline should be:

- Option A: Current (manager="good", $64K total) - requires explaining why "average" manager is a $2K cut
- Option B: Adjusted (manager="average", $62K total) - makes "average" the true baseline

### 2. Fix `formatAttribute()` Function

**File:** `student_survey.html` (lines 1182-1231)

Current issues:

- Training attribute only shows aggregate change (e.g., "-$1.5K") without explaining it affects Tuition + Certifications
- Manager attribute doesn't explain it affects Managerial Training component
- Flexibility attribute shows investment amount but not component breakdown

**Changes needed:**

```javascript
case 'training':
    // Show that this affects multiple components
    const trainingChange = value - baseline.training;
    if (trainingChange === 0) return null;
    
    // Calculate component breakdown
    const optionValues = valuesFromOption({...baseline, training: value});
    const baselineValues = valuesFromOption(baseline);
    const tuitionChange = optionValues.Tuition - baselineValues.Tuition;
    const certChange = optionValues.Certifications - baselineValues.Certifications;
    
    return `<strong>📚 Professional Development:</strong> <span>Total budget changes from $${baseline.training}K to $${value}K</span><br>
    <em>This affects: Tuition Reimbursement (${tuitionChange > 0 ? '+' : ''}$${tuitionChange}) and Certifications (${certChange > 0 ? '+' : ''}$${certChange})</em>`;
```

Similar updates for manager and flexibility attributes.

### 3. Simplify Table Presentation

**File:** `student_survey.html` (lines 1131-1180)

Current table shows all 9 components. Consider:

- **Option A (Recommended):** Group related components
  - "Development (Tuition + Certifications + Managerial Training)"
  - Show subtotals for clarity
- **Option B:** Keep detailed but add visual grouping (borders, shading)

### 4. Add Summary Section Above Tables

**File:** `student_survey.html` (lines 636-659)

Add a new "What Changed" summary box that lists:

- Primary attribute changes (salary, training, manager, flexibility)
- Which components are affected by each change
- Net impact on total compensation

### 5. Test All 8 Choice Tasks

Review each task's options to ensure:

- Text descriptions accurately reflect table changes
- No "hidden" changes that aren't explained
- Consistent messaging across all tasks

**Tasks to audit:**

- Task 1: Option A (training=1.0K), Option B (training=4.5K, manager="good", flexibility="hybrid")
- Task 2-8: All options

### 6. Update Baseline Definition (if needed)

**File:** `student_survey.html` (line 1509-1519)

If we determine baseline should be manager="average":

```javascript
const baselineValuesUSD = {
    Flexibility: 1500,
    Certifications: 1000,
    Tuition: 1500,
    PTO: 2500,
    Retirement: 3500,
    Health: 5000,
    'Annual Raises': 2000,
    'Base Salary': 45000,
    'Managerial Training': 0  // Changed from 2000 to 0 for "average" manager baseline
};
```

And update total from $64K to $62K.

## Files to Modify

- `student_survey.html` (primary file with all logic)

## Testing Checklist

- [ ] Load Task 1, verify Option A text matches table
- [ ] Load Task 1, verify Option B text matches table  
- [ ] Verify all 8 tasks show consistent descriptions
- [ ] Confirm no "hidden" changes in any option
- [ ] Check that users can understand what changed and why

### To-dos

- [ ] Audit baseline definition and determine if Managerial Training should be $2K or $0
- [ ] Update formatAttribute() to show component-level breakdowns for training, manager, and flexibility
- [ ] Simplify or group table presentation to reduce cognitive load
- [ ] Add 'What Changed' summary section above tables
- [ ] Test all 8 choice tasks to verify descriptions match tables