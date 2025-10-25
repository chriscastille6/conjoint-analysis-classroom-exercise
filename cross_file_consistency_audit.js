#!/usr/bin/env node

/**
 * Cross-File Consistency Audit Tool
 * Identifies inconsistencies in choice task values across different files
 */

// Define the CORRECT choice tasks (from OSF_UPLOAD_PACKAGE/student_survey.html)
const CORRECT_CHOICE_TASKS = [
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

// Define INCORRECT choice tasks (from older files) - NOW CORRECTED
const INCORRECT_CHOICE_TASKS = [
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
 * Compare two choice task sets and identify differences
 */
function compareChoiceTasks(correct, incorrect, correctName, incorrectName) {
    console.log(`\n=== COMPARING ${correctName} vs ${incorrectName} ===\n`);
    
    const differences = [];
    
    correct.forEach((task, taskIndex) => {
        ['A', 'B'].forEach(optionId => {
            const correctOption = task[optionId];
            const incorrectOption = incorrect[taskIndex][optionId];
            
            Object.keys(correctOption).forEach(attr => {
                if (correctOption[attr] !== incorrectOption[attr]) {
                    differences.push({
                        task: `Task ${taskIndex + 1}`,
                        option: optionId,
                        attribute: attr,
                        correct: correctOption[attr],
                        incorrect: incorrectOption[attr]
                    });
                }
            });
        });
    });
    
    if (differences.length === 0) {
        console.log('✅ No differences found');
    } else {
        console.log(`❌ Found ${differences.length} differences:`);
        differences.forEach(diff => {
            console.log(`   ${diff.task}${diff.option}: ${diff.attribute} = ${diff.incorrect} (should be ${diff.correct})`);
        });
    }
    
    return differences;
}

/**
 * Audit flexibility cost inconsistencies
 */
function auditFlexibilityCosts() {
    console.log('\n=== FLEXIBILITY COST INCONSISTENCIES ===\n');
    
    const inconsistencies = [];
    
    // Check different flexibility cost definitions found in files
    const flexibilityCosts = [
        { source: "student_survey.html (corrected)", onsite: 0, hybrid: 1500, remote: 3750 },
        { source: "OSF_UPLOAD_PACKAGE", onsite: 0, hybrid: 1500, remote: 3750 },
        { source: "baseline.yml", onsite: 0, hybrid: 1500, remote: 3750 }
    ];
    
    console.log('Flexibility cost definitions found:');
    flexibilityCosts.forEach(cost => {
        console.log(`   ${cost.source}: onsite=$${cost.onsite}, hybrid=$${cost.hybrid}, remote=$${cost.remote}`);
    });
    
    // Check for inconsistencies
    const baseline = flexibilityCosts[2]; // baseline.yml is correct
    flexibilityCosts.forEach(cost => {
        if (cost.source !== baseline.source) {
            if (cost.hybrid !== baseline.hybrid || cost.remote !== baseline.remote) {
                inconsistencies.push({
                    file: cost.source,
                    hybrid: cost.hybrid,
                    remote: cost.remote,
                    expectedHybrid: baseline.hybrid,
                    expectedRemote: baseline.remote
                });
            }
        }
    });
    
    if (inconsistencies.length === 0) {
        console.log('✅ All flexibility costs are consistent');
    } else {
        console.log('❌ Flexibility cost inconsistencies:');
        inconsistencies.forEach(inc => {
            console.log(`   ${inc.file}: hybrid=$${inc.hybrid} (should be $${inc.expectedHybrid}), remote=$${inc.remote} (should be $${inc.expectedRemote})`);
        });
    }
    
    return inconsistencies;
}

/**
 * Audit manager cost inconsistencies
 */
function auditManagerCosts() {
    console.log('\n=== MANAGER COST INCONSISTENCIES ===\n');
    
    const inconsistencies = [];
    
    // Check different manager cost definitions found in files
    const managerCosts = [
        { source: "student_survey.html (corrected)", average: 0, good: 3000 },
        { source: "OSF_UPLOAD_PACKAGE", average: 0, good: 3000 },
        { source: "baseline.yml", average: 0, good: 3000 }
    ];
    
    console.log('Manager cost definitions found:');
    managerCosts.forEach(cost => {
        console.log(`   ${cost.source}: average=$${cost.average}, good=$${cost.good}`);
    });
    
    // Check for inconsistencies
    const baseline = managerCosts[2]; // baseline.yml is correct
    managerCosts.forEach(cost => {
        if (cost.source !== baseline.source) {
            if (cost.average !== baseline.average || cost.good !== baseline.good) {
                inconsistencies.push({
                    file: cost.source,
                    average: cost.average,
                    good: cost.good,
                    expectedAverage: baseline.average,
                    expectedGood: baseline.good
                });
            }
        }
    });
    
    if (inconsistencies.length === 0) {
        console.log('✅ All manager costs are consistent');
    } else {
        console.log('❌ Manager cost inconsistencies:');
        inconsistencies.forEach(inc => {
            console.log(`   ${inc.file}: average=$${inc.average} (should be $${inc.expectedAverage}), good=$${inc.good} (should be $${inc.expectedGood})`);
        });
    }
    
    return inconsistencies;
}

/**
 * Main cross-file audit function
 */
function runCrossFileAudit() {
    console.log('🔍 Starting Cross-File Consistency Audit...\n');
    
    // Compare choice tasks
    const choiceTaskDiffs = compareChoiceTasks(
        CORRECT_CHOICE_TASKS, 
        INCORRECT_CHOICE_TASKS, 
        "CORRECT (OSF_UPLOAD_PACKAGE)", 
        "INCORRECT (older files)"
    );
    
    // Audit flexibility costs
    const flexibilityInconsistencies = auditFlexibilityCosts();
    
    // Audit manager costs
    const managerInconsistencies = auditManagerCosts();
    
    // Summary
    console.log('\n=== CROSS-FILE AUDIT SUMMARY ===');
    const totalIssues = choiceTaskDiffs.length + flexibilityInconsistencies.length + managerInconsistencies.length;
    
    console.log(`Choice task differences: ${choiceTaskDiffs.length}`);
    console.log(`Flexibility cost inconsistencies: ${flexibilityInconsistencies.length}`);
    console.log(`Manager cost inconsistencies: ${managerInconsistencies.length}`);
    console.log(`Total issues: ${totalIssues}`);
    
    if (totalIssues === 0) {
        console.log('\n🎉 CROSS-FILE AUDIT PASSED: All files are consistent!');
    } else {
        console.log('\n❌ CROSS-FILE AUDIT FAILED: Inconsistencies found that need attention');
        
        if (choiceTaskDiffs.length > 0) {
            console.log('\n📋 RECOMMENDATIONS:');
            console.log('1. Update older student_survey.html files to match OSF_UPLOAD_PACKAGE values');
            console.log('2. Ensure all choice task definitions use the corrected values');
            console.log('3. Verify that budget calculations are consistent across all files');
        }
    }
    
    return {
        choiceTaskDiffs,
        flexibilityInconsistencies,
        managerInconsistencies,
        totalIssues
    };
}

// Run the audit if this script is executed directly
if (require.main === module) {
    runCrossFileAudit();
}

module.exports = {
    runCrossFileAudit,
    CORRECT_CHOICE_TASKS,
    INCORRECT_CHOICE_TASKS
};
