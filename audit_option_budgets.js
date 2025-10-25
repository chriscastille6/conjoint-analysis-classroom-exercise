// Location: /cnjoint analysis/audit_option_budgets.js
// Purpose: Audit all option profiles to verify $59K total (representing $5K cut from $64K baseline)
// Why: Ensure all student-facing options reflect the budget constraint accurately
// Relevant Files: student_survey.html

const choiceSets = [
    // Task 1: Salary-First vs Development-Heavy
    { A: {salary: 45.0, training: 1.0, manager: "average", flexibility: "onsite"},
      B: {salary: 38.0, training: 4.5, manager: "good", flexibility: "hybrid"} },
    // Task 2: Salary-First vs Flex/Lifestyle  
    { A: {salary: 43.5, training: 2.5, manager: "average", flexibility: "onsite"},
      B: {salary: 42.0, training: 2.5, manager: "average", flexibility: "remote"} },
    // Task 3: Development-Heavy vs Flex/Lifestyle
    { A: {salary: 38.5, training: 4.5, manager: "good", flexibility: "onsite"},
      B: {salary: 40.5, training: 4.0, manager: "average", flexibility: "remote"} },
    // Task 4: Balanced variants
    { A: {salary: 39.0, training: 3.5, manager: "good", flexibility: "hybrid"},
      B: {salary: 41.0, training: 3.5, manager: "average", flexibility: "remote"} },
    // Task 5
    { A: {salary: 43.0, training: 2.5, manager: "average", flexibility: "hybrid"},
      B: {salary: 39.5, training: 3.5, manager: "good", flexibility: "onsite"} },
    // Task 6
    { A: {salary: 40.5, training: 4.0, manager: "average", flexibility: "remote"},
      B: {salary: 40.0, training: 2.5, manager: "good", flexibility: "hybrid"} },
    // Task 7
    { A: {salary: 38.5, training: 3.0, manager: "good", flexibility: "remote"},
      B: {salary: 44.5, training: 1.5, manager: "average", flexibility: "onsite"} },
    // Task 8
    { A: {salary: 37.5, training: 5.0, manager: "good", flexibility: "hybrid"},
      B: {salary: 43.0, training: 3.0, manager: "average", flexibility: "onsite"} }
];

// Fixed component costs
const BASELINE_COMPONENTS = {
    health: 5.0,        // Health insurance ($5K)
    retirement: 3.5,    // 401k + pension ($3.5K)
    pto: 2.5,          // PTO value ($2.5K)
    raises: 2.0,       // Expected raises ($2K)
    managerBase: 0.0   // Average manager (baseline, no extra cost)
};

const VARIABLE_COSTS = {
    managerGood: 3.0,     // Good manager = +$3K
    flexibilityHybrid: 0.5,  // Hybrid work = +$500
    flexibilityRemote: 1.5   // Remote work = +$1.5K
};

const TARGET_TOTAL = 59.0; // $59K per employee (after $5K cut from $64K baseline)

function calculateTotal(option) {
    let total = 0;
    
    // Salary
    total += option.salary;
    
    // Training/Development
    total += option.training;
    
    // Fixed components (same for all options)
    total += BASELINE_COMPONENTS.health;
    total += BASELINE_COMPONENTS.retirement;
    total += BASELINE_COMPONENTS.pto;
    total += BASELINE_COMPONENTS.raises;
    
    // Manager cost
    if (option.manager === "good") {
        total += VARIABLE_COSTS.managerGood;
    }
    // "average" manager has no additional cost (already in baseline)
    
    // Flexibility cost
    if (option.flexibility === "hybrid") {
        total += VARIABLE_COSTS.flexibilityHybrid;
    } else if (option.flexibility === "remote") {
        total += VARIABLE_COSTS.flexibilityRemote;
    }
    // "onsite" has no additional cost
    
    return total;
}

function auditOptions() {
    console.log("=" .repeat(80));
    console.log("OPTION BUDGET AUDIT REPORT");
    console.log("Target Total: $" + TARGET_TOTAL + "K per employee");
    console.log("Baseline: $64K | Current Budget: $59K | Cut: $5K");
    console.log("=" .repeat(80));
    console.log("");
    
    let allValid = true;
    let optionNumber = 1;
    
    choiceSets.forEach((task, taskIndex) => {
        console.log(`TASK ${taskIndex + 1}:`);
        console.log("-".repeat(80));
        
        // Audit Option A
        const totalA = calculateTotal(task.A);
        const validA = Math.abs(totalA - TARGET_TOTAL) < 0.01; // Allow for rounding
        console.log(`  Option ${optionNumber} (A):`);
        console.log(`    Salary:       $${task.A.salary.toFixed(1)}K`);
        console.log(`    Training:     $${task.A.training.toFixed(1)}K`);
        console.log(`    Health:       $${BASELINE_COMPONENTS.health.toFixed(1)}K (fixed)`);
        console.log(`    Retirement:   $${BASELINE_COMPONENTS.retirement.toFixed(1)}K (fixed)`);
        console.log(`    PTO:          $${BASELINE_COMPONENTS.pto.toFixed(1)}K (fixed)`);
        console.log(`    Raises:       $${BASELINE_COMPONENTS.raises.toFixed(1)}K (fixed)`);
        console.log(`    Manager:      $${task.A.manager === "good" ? VARIABLE_COSTS.managerGood.toFixed(1) : "0.0"}K (${task.A.manager})`);
        console.log(`    Flexibility:  $${task.A.flexibility === "hybrid" ? VARIABLE_COSTS.flexibilityHybrid.toFixed(1) : task.A.flexibility === "remote" ? VARIABLE_COSTS.flexibilityRemote.toFixed(1) : "0.0"}K (${task.A.flexibility})`);
        console.log(`    TOTAL:        $${totalA.toFixed(1)}K ${validA ? "✓" : "✗ ERROR"}`);
        if (!validA) {
            console.log(`    ** PROBLEM: Should be $${TARGET_TOTAL}K, but is $${totalA.toFixed(1)}K (difference: $${(totalA - TARGET_TOTAL).toFixed(1)}K)`);
            allValid = false;
        }
        console.log("");
        optionNumber++;
        
        // Audit Option B
        const totalB = calculateTotal(task.B);
        const validB = Math.abs(totalB - TARGET_TOTAL) < 0.01;
        console.log(`  Option ${optionNumber} (B):`);
        console.log(`    Salary:       $${task.B.salary.toFixed(1)}K`);
        console.log(`    Training:     $${task.B.training.toFixed(1)}K`);
        console.log(`    Health:       $${BASELINE_COMPONENTS.health.toFixed(1)}K (fixed)`);
        console.log(`    Retirement:   $${BASELINE_COMPONENTS.retirement.toFixed(1)}K (fixed)`);
        console.log(`    PTO:          $${BASELINE_COMPONENTS.pto.toFixed(1)}K (fixed)`);
        console.log(`    Raises:       $${BASELINE_COMPONENTS.raises.toFixed(1)}K (fixed)`);
        console.log(`    Manager:      $${task.B.manager === "good" ? VARIABLE_COSTS.managerGood.toFixed(1) : "0.0"}K (${task.B.manager})`);
        console.log(`    Flexibility:  $${task.B.flexibility === "hybrid" ? VARIABLE_COSTS.flexibilityHybrid.toFixed(1) : task.B.flexibility === "remote" ? VARIABLE_COSTS.flexibilityRemote.toFixed(1) : "0.0"}K (${task.B.flexibility})`);
        console.log(`    TOTAL:        $${totalB.toFixed(1)}K ${validB ? "✓" : "✗ ERROR"}`);
        if (!validB) {
            console.log(`    ** PROBLEM: Should be $${TARGET_TOTAL}K, but is $${totalB.toFixed(1)}K (difference: $${(totalB - TARGET_TOTAL).toFixed(1)}K)`);
            allValid = false;
        }
        console.log("");
        optionNumber++;
    });
    
    console.log("=" .repeat(80));
    if (allValid) {
        console.log("✓ ALL OPTIONS VALID - Every option totals exactly $59K");
    } else {
        console.log("✗ ERRORS FOUND - Some options do not total $59K");
    }
    console.log("=" .repeat(80));
    
    // Summary statistics
    console.log("\nSUMMARY:");
    console.log(`Total options audited: ${choiceSets.length * 2}`);
    console.log(`Total tasks: ${choiceSets.length}`);
    console.log(`Target per option: $${TARGET_TOTAL}K`);
    console.log(`Budget cut from baseline: $5K (from $64K to $59K)`);
}

// Run the audit
auditOptions();

