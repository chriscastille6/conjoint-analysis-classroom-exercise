#!/usr/bin/env node

/**
 * Comprehensive Option Audit Tool
 * Audits all conjoint analysis options for logical consistency, description accuracy, and baseline alignment
 */

// Baseline configuration (from analysis/baseline.yml)
const BASELINE_CONFIG = {
    components: {
        'Base Salary': 45000,
        'Annual Raises': 2000,
        'Health': 5000,
        'Retirement': 3500,
        'PTO': 2500,
        'Tuition': 1500,
        'Certifications': 1000,
        'Managerial Training': 2000,
        'Flexibility': 1500
    },
    baseline_total: 64000,
    reduced_total: 59000,
    net_loss: 5000,
    flexibility_rules: {
        onsite: 0,
        hybrid: 1500,
        remote: 3750
    },
    manager_rules: {
        average: 0,
        good: 3000
    }
};

// All choice tasks from student_survey.html (CORRECTED VERSION)
const CHOICE_TASKS = [
    // Task 1: Salary-First vs Development-Heavy
    { A: {salary: 45.0, training: 1.0, manager: "average", flexibility: "onsite"},
      B: {salary: 37.0, training: 4.5, manager: "good", flexibility: "hybrid"} },
    // Task 2: Salary-First vs Flex/Lifestyle  
    { A: {salary: 43.5, training: 2.5, manager: "average", flexibility: "onsite"},
      B: {salary: 39.75, training: 2.5, manager: "average", flexibility: "remote"} },
    // Task 3: Development-Heavy vs Flex/Lifestyle
    { A: {salary: 38.5, training: 4.5, manager: "good", flexibility: "onsite"},
      B: {salary: 38.25, training: 4.0, manager: "average", flexibility: "remote"} },
    // Task 4: Balanced variants
    { A: {salary: 38.0, training: 3.5, manager: "good", flexibility: "hybrid"},
      B: {salary: 38.75, training: 3.5, manager: "average", flexibility: "remote"} },
    // Task 5
    { A: {salary: 42.0, training: 2.5, manager: "average", flexibility: "hybrid"},
      B: {salary: 39.5, training: 3.5, manager: "good", flexibility: "onsite"} },
    // Task 6
    { A: {salary: 38.25, training: 4.0, manager: "average", flexibility: "remote"},
      B: {salary: 39.0, training: 2.5, manager: "good", flexibility: "hybrid"} },
    // Task 7
    { A: {salary: 36.25, training: 3.0, manager: "good", flexibility: "remote"},
      B: {salary: 44.5, training: 1.5, manager: "average", flexibility: "onsite"} },
    // Task 8
    { A: {salary: 36.5, training: 5.0, manager: "good", flexibility: "hybrid"},
      B: {salary: 43.0, training: 3.0, manager: "average", flexibility: "onsite"} }
];

/**
 * Convert option to component values
 */
function valuesFromOption(option) {
    const values = {
        'Base Salary': option.salary * 1000,
        'Annual Raises': BASELINE_CONFIG.components['Annual Raises'],
        'Health': BASELINE_CONFIG.components['Health'],
        'Retirement': BASELINE_CONFIG.components['Retirement'],
        'PTO': BASELINE_CONFIG.components['PTO']
    };
    
    // Training split between tuition and certifications
    const trainingTotal = option.training * 1000;
    if (trainingTotal > 2500) {
        values['Tuition'] = Math.min(3000, trainingTotal - 500);
        values['Certifications'] = Math.max(500, trainingTotal - values['Tuition']);
    } else if (trainingTotal > 0) {
        values['Tuition'] = Math.max(500, trainingTotal * 0.6);
        values['Certifications'] = Math.max(0, trainingTotal - values['Tuition']);
    } else {
        values['Tuition'] = 0;
        values['Certifications'] = 0;
    }
    
    // Manager cost
    values['Managerial Training'] = option.manager === 'good' ? 
        BASELINE_CONFIG.manager_rules.good : BASELINE_CONFIG.manager_rules.average;
    
    // Flexibility cost
    values['Flexibility'] = BASELINE_CONFIG.flexibility_rules[option.flexibility] || 0;
    
    return values;
}

/**
 * Audit a single option for logical consistency
 */
function auditOption(taskId, optionId, option) {
    const values = valuesFromOption(option);
    const baseline = BASELINE_CONFIG.components;
    const issues = [];
    const warnings = [];
    
    // Calculate total
    const total = Object.values(values).reduce((sum, val) => sum + val, 0);
    
    // 1. Check total budget consistency
    if (Math.abs(total - BASELINE_CONFIG.reduced_total) > 1) {
        issues.push(`Total budget mismatch: $${total} vs expected $${BASELINE_CONFIG.reduced_total}`);
    }
    
    // 2. Check net loss
    const netLoss = BASELINE_CONFIG.baseline_total - total;
    if (Math.abs(netLoss - BASELINE_CONFIG.net_loss) > 1) {
        issues.push(`Net loss mismatch: $${netLoss} vs expected $${BASELINE_CONFIG.net_loss}`);
    }
    
    // 3. Check component deltas for logical consistency
    Object.keys(values).forEach(component => {
        const delta = values[component] - baseline[component];
        const pctChange = baseline[component] === 0 ? 0 : (delta / baseline[component]) * 100;
        
        // Check for extreme changes that might be illogical
        if (Math.abs(pctChange) > 200) {
            warnings.push(`${component}: Extreme change of ${pctChange.toFixed(1)}% ($${delta})`);
        }
        
        // Check for negative values where they shouldn't exist
        if (values[component] < 0) {
            issues.push(`${component}: Negative value $${values[component]} is impossible`);
        }
    });
    
    // 4. Check salary vs training trade-offs
    const salaryDelta = values['Base Salary'] - baseline['Base Salary'];
    const trainingDelta = (values['Tuition'] || 0) + (values['Certifications'] || 0) - 
                         (baseline['Tuition'] + baseline['Certifications']);
    
    if (salaryDelta < -10000 && trainingDelta < 0) {
        warnings.push(`Large salary cut ($${salaryDelta}) with training reduction may be unrealistic`);
    }
    
    if (salaryDelta > 5000 && trainingDelta > 2000) {
        warnings.push(`Large salary increase ($${salaryDelta}) with training increase may be unrealistic`);
    }
    
    // 5. Check manager vs flexibility combinations
    const managerDelta = values['Managerial Training'] - baseline['Managerial Training'];
    const flexibilityDelta = values['Flexibility'] - baseline['Flexibility'];
    
    if (managerDelta > 0 && flexibilityDelta > 2000) {
        warnings.push(`High-cost combination: Good manager + high flexibility may be unrealistic`);
    }
    
    // 6. Check for impossible combinations
    if (option.salary < 30 && option.training > 4) {
        issues.push(`Impossible combination: Very low salary ($${option.salary}K) with high training ($${option.training}K)`);
    }
    
    if (option.salary > 50 && option.training > 3) {
        warnings.push(`High-cost combination: High salary ($${option.salary}K) with substantial training ($${option.training}K)`);
    }
    
    return {
        taskId,
        optionId,
        option,
        values,
        total,
        netLoss,
        issues,
        warnings,
        isValid: issues.length === 0
    };
}

/**
 * Audit all options across all tasks
 */
function auditAllOptions() {
    console.log('=== COMPREHENSIVE OPTION AUDIT ===\n');
    
    const results = [];
    let totalIssues = 0;
    let totalWarnings = 0;
    
    CHOICE_TASKS.forEach((task, taskIndex) => {
        const taskId = `Task ${taskIndex + 1}`;
        
        ['A', 'B'].forEach(optionId => {
            const option = task[optionId];
            const audit = auditOption(taskId, optionId, option);
            results.push(audit);
            
            if (audit.issues.length > 0) {
                totalIssues += audit.issues.length;
                console.log(`❌ ${taskId}${optionId}: ${audit.issues.length} issues`);
                audit.issues.forEach(issue => console.log(`   - ${issue}`));
            }
            
            if (audit.warnings.length > 0) {
                totalWarnings += audit.warnings.length;
                console.log(`⚠️  ${taskId}${optionId}: ${audit.warnings.length} warnings`);
                audit.warnings.forEach(warning => console.log(`   - ${warning}`));
            }
            
            if (audit.issues.length === 0 && audit.warnings.length === 0) {
                console.log(`✅ ${taskId}${optionId}: No issues`);
            }
        });
    });
    
    console.log(`\n=== AUDIT SUMMARY ===`);
    console.log(`Total options audited: ${results.length}`);
    console.log(`Options with issues: ${results.filter(r => r.issues.length > 0).length}`);
    console.log(`Options with warnings: ${results.filter(r => r.warnings.length > 0).length}`);
    console.log(`Total issues: ${totalIssues}`);
    console.log(`Total warnings: ${totalWarnings}`);
    
    if (totalIssues === 0) {
        console.log(`\n✅ All options pass basic validation!`);
    } else {
        console.log(`\n❌ ${totalIssues} issues found that need attention.`);
    }
    
    return results;
}

/**
 * Check baseline consistency across different files
 */
function auditBaselineConsistency() {
    console.log('\n=== BASELINE CONSISTENCY AUDIT ===\n');
    
    const issues = [];
    
    // Check if baseline components sum to baseline total
    const componentSum = Object.values(BASELINE_CONFIG.components).reduce((sum, val) => sum + val, 0);
    if (componentSum !== BASELINE_CONFIG.baseline_total) {
        issues.push(`Component sum ($${componentSum}) ≠ baseline total ($${BASELINE_CONFIG.baseline_total})`);
    }
    
    // Check if reduced total + net loss = baseline total
    if (BASELINE_CONFIG.reduced_total + BASELINE_CONFIG.net_loss !== BASELINE_CONFIG.baseline_total) {
        issues.push(`Reduced total + net loss ($${BASELINE_CONFIG.reduced_total + BASELINE_CONFIG.net_loss}) ≠ baseline total ($${BASELINE_CONFIG.baseline_total})`);
    }
    
    // Check flexibility rules consistency
    if (BASELINE_CONFIG.flexibility_rules.onsite !== 0) {
        issues.push(`Onsite flexibility cost should be $0, found $${BASELINE_CONFIG.flexibility_rules.onsite}`);
    }
    
    if (BASELINE_CONFIG.flexibility_rules.hybrid !== 1500) {
        issues.push(`Hybrid flexibility cost should be $1500, found $${BASELINE_CONFIG.flexibility_rules.hybrid}`);
    }
    
    if (BASELINE_CONFIG.flexibility_rules.remote !== 3750) {
        issues.push(`Remote flexibility cost should be $3750, found $${BASELINE_CONFIG.flexibility_rules.remote}`);
    }
    
    // Check manager rules consistency
    if (BASELINE_CONFIG.manager_rules.average !== 0) {
        issues.push(`Average manager cost should be $0, found $${BASELINE_CONFIG.manager_rules.average}`);
    }
    
    if (BASELINE_CONFIG.manager_rules.good !== 3000) {
        issues.push(`Good manager cost should be $3000, found $${BASELINE_CONFIG.manager_rules.good}`);
    }
    
    if (issues.length === 0) {
        console.log('✅ Baseline configuration is consistent');
    } else {
        console.log('❌ Baseline consistency issues:');
        issues.forEach(issue => console.log(`   - ${issue}`));
    }
    
    return issues;
}

/**
 * Check option description logic
 */
function auditDescriptionLogic() {
    console.log('\n=== DESCRIPTION LOGIC AUDIT ===\n');
    
    const issues = [];
    
    // Test description generation for various scenarios
    const testCases = [
        { salary: 45.0, training: 1.0, manager: "average", flexibility: "onsite" },
        { salary: 37.0, training: 4.5, manager: "good", flexibility: "hybrid" },
        { salary: 36.25, training: 3.0, manager: "good", flexibility: "remote" }
    ];
    
    testCases.forEach((option, index) => {
        const values = valuesFromOption(option);
        const baseline = BASELINE_CONFIG.components;
        
        // Check if descriptions would be logical
        const salaryDelta = values['Base Salary'] - baseline['Base Salary'];
        const devTotal = (values['Tuition'] || 0) + (values['Certifications'] || 0);
        const baseDevTotal = baseline['Tuition'] + baseline['Certifications'];
        const devDelta = devTotal - baseDevTotal;
        
        // Check for contradictory descriptions
        if (salaryDelta < 0 && devDelta < 0) {
            issues.push(`Test case ${index + 1}: Both salary and development decrease - ensure descriptions reflect losses`);
        }
        
        if (salaryDelta > 0 && devDelta > 0) {
            issues.push(`Test case ${index + 1}: Both salary and development increase - ensure descriptions reflect gains`);
        }
        
        // Check for extreme values that need special handling
        if (Math.abs(salaryDelta) > 10000) {
            issues.push(`Test case ${index + 1}: Extreme salary change ($${salaryDelta}) needs careful description`);
        }
        
        if (devTotal === 0 && baseline['Tuition'] + baseline['Certifications'] > 0) {
            issues.push(`Test case ${index + 1}: Complete elimination of development budget needs clear explanation`);
        }
    });
    
    if (issues.length === 0) {
        console.log('✅ Description logic appears sound');
    } else {
        console.log('❌ Description logic issues:');
        issues.forEach(issue => console.log(`   - ${issue}`));
    }
    
    return issues;
}

/**
 * Main audit function
 */
function runComprehensiveAudit() {
    console.log('🔍 Starting Comprehensive Option Audit...\n');
    
    // Run all audit functions
    const baselineIssues = auditBaselineConsistency();
    const descriptionIssues = auditDescriptionLogic();
    const optionResults = auditAllOptions();
    
    // Summary
    console.log('\n=== FINAL AUDIT SUMMARY ===');
    const totalIssues = baselineIssues.length + descriptionIssues.length + 
                       optionResults.reduce((sum, r) => sum + r.issues.length, 0);
    const totalWarnings = optionResults.reduce((sum, r) => sum + r.warnings.length, 0);
    
    console.log(`Total issues found: ${totalIssues}`);
    console.log(`Total warnings: ${totalWarnings}`);
    
    if (totalIssues === 0) {
        console.log('\n🎉 AUDIT PASSED: All options are logically consistent!');
        if (totalWarnings > 0) {
            console.log(`⚠️  ${totalWarnings} warnings found - review recommended but not critical`);
        }
    } else {
        console.log('\n❌ AUDIT FAILED: Issues found that need attention');
    }
    
    return {
        baselineIssues,
        descriptionIssues,
        optionResults,
        totalIssues,
        totalWarnings
    };
}

// Run the audit if this script is executed directly
if (require.main === module) {
    runComprehensiveAudit();
}

module.exports = {
    auditAllOptions,
    auditBaselineConsistency,
    auditDescriptionLogic,
    runComprehensiveAudit,
    BASELINE_CONFIG,
    CHOICE_TASKS
};
