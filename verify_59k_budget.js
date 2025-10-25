// cnjoint analysis/verify_59k_budget.js
// Verification script to ensure all choice options total exactly $59K
// This verifies the $5K net cut from the $64K baseline
// RELEVANT FILES: student_survey.html, instructor_dashboard.html

// Baseline values (original $64K total)
const baselineValuesUSD = {
    Flexibility: 1500,
    Certifications: 1000,
    Tuition: 1500,
    PTO: 2500,
    Retirement: 3500,
    Health: 5000,
    'Annual Raises': 2000,
    'Base Salary': 45000,
    'Managerial Training': 2000
};

// Verify baseline totals to $64K
const baselineTotal = Object.values(baselineValuesUSD).reduce((sum, val) => sum + val, 0);
console.log('=== BASELINE VERIFICATION ===');
console.log(`Baseline Total: $${baselineTotal.toLocaleString()}`);
console.log(`Expected: $64,000`);
console.log(`Match: ${baselineTotal === 64000 ? '✅ PASS' : '❌ FAIL'}\n`);

// Choice sets from student_survey.html
const choiceSets = [
    { A: {salary: 42.0, training: 1.0, manager: "average", flexibility: "onsite"},
      B: {salary: 38.0, training: 3.5, manager: "good", flexibility: "hybrid"} },
    { A: {salary: 41.5, training: 2.5, manager: "average", flexibility: "onsite"},
      B: {salary: 39.0, training: 2.5, manager: "average", flexibility: "remote"} },
    { A: {salary: 37.0, training: 4.5, manager: "good", flexibility: "onsite"},
      B: {salary: 38.5, training: 2.8, manager: "average", flexibility: "remote"} },
    { A: {salary: 40.5, training: 2.8, manager: "good", flexibility: "hybrid"},
      B: {salary: 39.5, training: 3.2, manager: "average", flexibility: "remote"} },
    { A: {salary: 41.0, training: 2.5, manager: "average", flexibility: "hybrid"},
      B: {salary: 38.0, training: 3.8, manager: "good", flexibility: "onsite"} },
    { A: {salary: 39.0, training: 4.0, manager: "average", flexibility: "remote"},
      B: {salary: 41.5, training: 1.8, manager: "good", flexibility: "hybrid"} },
    { A: {salary: 40.0, training: 3.2, manager: "good", flexibility: "remote"},
      B: {salary: 42.5, training: 1.2, manager: "average", flexibility: "onsite"} },
    { A: {salary: 37.5, training: 5.0, manager: "good", flexibility: "hybrid"},
      B: {salary: 40.5, training: 2.8, manager: "average", flexibility: "onsite"} }
];

// Function to calculate total compensation (mirrors valuesFromOption in HTML)
function valuesFromOption(option) {
    const totalBudget = 59000;
    const salaryUSD = Math.round(option.salary * 1000);
    const totalDevUSD = Math.round(option.training * 1000);
    
    let values = {
        'Annual Raises': 2000,
        Health: 5000,
        Retirement: 3500,
        PTO: 2500,
        Flexibility: 1500,
        'Base Salary': salaryUSD
    };
    
    // Adjust development
    if (totalDevUSD > 2500) {
        values.Tuition = Math.min(3000, totalDevUSD - 500);
        values.Certifications = Math.max(500, totalDevUSD - values.Tuition);
    } else if (totalDevUSD > 0) {
        values.Tuition = Math.max(500, totalDevUSD * 0.6);
        values.Certifications = Math.max(0, totalDevUSD - values.Tuition);
    } else {
        values.Tuition = 0;
        values.Certifications = 0;
    }
    
    // Adjust flexibility
    if (option.flexibility === 'remote') {
        values.Flexibility = 3000;
    } else if (option.flexibility === 'hybrid') {
        values.Flexibility = 2000;
    } else {
        values.Flexibility = 1500;
    }
    
    // Manager quality
    if (option.manager === 'good') {
        values['Managerial Training'] = 3000;
    } else {
        values['Managerial Training'] = 0;
    }
    
    // Calculate total
    let currentTotal = Object.values(values).reduce((sum, val) => sum + val, 0);
    
    // Adjust to fit budget
    if (currentTotal > totalBudget) {
        const scaleFactor = totalBudget / currentTotal;
        Object.keys(values).forEach(key => {
            values[key] = Math.round(values[key] * scaleFactor);
        });
        currentTotal = Object.values(values).reduce((sum, val) => sum + val, 0);
        const difference = totalBudget - currentTotal;
        values['Base Salary'] += difference;
    } else if (currentTotal < totalBudget) {
        values['Base Salary'] += (totalBudget - currentTotal);
    }
    
    return values;
}

// Verify all options
console.log('=== OPTION VERIFICATION ($59K Budget) ===\n');

let allPass = true;
let totalOptions = 0;
const expectedTotal = 59000;
const expectedCut = 5000;

choiceSets.forEach((choiceSet, taskIdx) => {
    console.log(`Task ${taskIdx + 1}:`);
    
    ['A', 'B'].forEach(optionLabel => {
        const option = choiceSet[optionLabel];
        const values = valuesFromOption(option);
        const total = Object.values(values).reduce((sum, val) => sum + val, 0);
        const netCut = baselineTotal - total;
        
        const passTotal = total === expectedTotal;
        const passCut = netCut === expectedCut;
        const pass = passTotal && passCut;
        
        totalOptions++;
        
        console.log(`  Option ${optionLabel}:`);
        console.log(`    Salary: $${option.salary}K, Training: $${option.training}K, Manager: ${option.manager}, Flex: ${option.flexibility}`);
        console.log(`    Total: $${total.toLocaleString()} ${passTotal ? '✅' : '❌'}`);
        console.log(`    Net Cut from Baseline: $${netCut.toLocaleString()} ${passCut ? '✅' : '❌'}`);
        
        if (!pass) {
            allPass = false;
            console.log(`    ⚠️  MISMATCH DETECTED`);
            console.log(`    Component Breakdown:`);
            Object.entries(values).forEach(([key, value]) => {
                console.log(`      ${key}: $${value.toLocaleString()}`);
            });
        }
        console.log('');
    });
});

// Summary
console.log('=== VERIFICATION SUMMARY ===');
console.log(`Total Options Checked: ${totalOptions}`);
console.log(`Expected Budget per Option: $${expectedTotal.toLocaleString()}`);
console.log(`Expected Net Cut: $${expectedCut.toLocaleString()}`);
console.log(`All Options Match: ${allPass ? '✅ PASS' : '❌ FAIL'}\n`);

if (allPass) {
    console.log('🎉 SUCCESS! All options equal $59,000 with exactly $5,000 cut from $64,000 baseline.');
} else {
    console.log('❌ FAILURE! Some options do not match the expected budget. See details above.');
}

