// Corrected choice sets - all options total exactly $59K with $5K net loss
// Fixed components: Annual Raises=$2K, Health=$5K, Retirement=$3.5K, PTO=$2.5K = $13K
// Variable budget: $46K (salary + training + manager + flexibility)
// Flexibility: Onsite=$0, Hybrid=$1.5K, Remote=$3.75K
// Manager: Average=$0, Good=$3K

const choiceSets = [
    // Task 1: Salary-First vs Development-Heavy
    { A: {salary: 45.0, training: 1.0, manager: "average", flexibility: "onsite"},   // 59K ✓
      B: {salary: 37.0, training: 4.5, manager: "good", flexibility: "hybrid"} },    // 59K ✓
    // Task 2: Salary-First vs Flex/Lifestyle  
    { A: {salary: 43.5, training: 2.5, manager: "average", flexibility: "onsite"},   // 59K ✓
      B: {salary: 39.75, training: 2.5, manager: "average", flexibility: "remote"} },// 59K ✓ (was 39.8)
    // Task 3: Development-Heavy vs Flex/Lifestyle
    { A: {salary: 38.5, training: 4.5, manager: "good", flexibility: "onsite"},      // 59K ✓
      B: {salary: 38.25, training: 4.0, manager: "average", flexibility: "remote"} },// 59K ✓ (was 38.2)
    // Task 4: Balanced variants
    { A: {salary: 38.0, training: 3.5, manager: "good", flexibility: "hybrid"},      // 59K ✓
      B: {salary: 38.75, training: 3.5, manager: "average", flexibility: "remote"} },// 59K ✓ (was 38.8)
    // Task 5
    { A: {salary: 42.0, training: 2.5, manager: "average", flexibility: "hybrid"},   // 59K ✓
      B: {salary: 39.5, training: 3.5, manager: "good", flexibility: "onsite"} },    // 59K ✓
    // Task 6
    { A: {salary: 38.25, training: 4.0, manager: "average", flexibility: "remote"},  // 59K ✓ (was 38.2)
      B: {salary: 39.0, training: 2.5, manager: "good", flexibility: "hybrid"} },    // 59K ✓
    // Task 7
    { A: {salary: 36.25, training: 3.0, manager: "good", flexibility: "remote"},     // 59K ✓ (was 36.2)
      B: {salary: 44.5, training: 1.5, manager: "average", flexibility: "onsite"} }, // 59K ✓
    // Task 8
    { A: {salary: 36.5, training: 5.0, manager: "good", flexibility: "hybrid"},      // 59K ✓
      B: {salary: 43.0, training: 3.0, manager: "average", flexibility: "onsite"} }  // 59K ✓
];

