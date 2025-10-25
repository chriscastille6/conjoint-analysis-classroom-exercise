# Total Rewards Optimization: A Conjoint Analysis Classroom Exercise

[![OSF Project](https://img.shields.io/badge/OSF-Project-blue)](https://osf.io/XXXXX/)
[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)
[![GitHub](https://img.shields.io/badge/GitHub-Repository-green)](https://github.com/ccastillec/website)

## Overview

An open educational resource for teaching conjoint analysis and total rewards optimization in graduate-level economics and management courses. This interactive classroom exercise helps students understand how to quantify employee preferences and make data-driven decisions about compensation and benefits.

**Developers:**
- Dr. Christopher Castille, Nicholls State University (Management & Marketing)
- Dr. Martin Meder, Nicholls State University (Economics)

## What's Included

This repository contains everything needed to implement this classroom exercise:

### 📊 Survey Instrument
- Interactive HTML/CSS/JavaScript survey (`student_survey.html`)
- Mobile-responsive design
- Real-time data collection
- No server required (runs locally)

### 📈 Analysis Tools
- Complete R analysis pipeline (`analysis.R`)
- Multiple instructor dashboard options:
  - Full-featured dashboard (`instructor_dashboard.R`)
  - Simplified versions for quick deployment
  - Basic results displays
- Automated visualization generation
- ROI and business impact calculations

### 📚 Teaching Materials
- Comprehensive teaching notes
- Implementation guide
- Learning objectives and outcomes
- Discussion prompts
- Classroom timing guide
- Assessment rubrics

### 🔬 IRB Materials
- Complete IRB exemption application
- Consent form templates
- Recruitment scripts
- Ethics documentation

### 📖 Documentation
- Setup instructions
- Troubleshooting guide
- Technical requirements
- FAQs

## Quick Start

### For Instructors

**Prerequisites:**
- R (≥ 4.0) with packages: `shiny`, `tidyverse`, `mlogit`, `scales`
- Web browser (Chrome, Firefox, Safari)
- 50-minute class period

**Basic Setup (5 minutes):**

1. Download this repository
2. Open R and run:
```r
source("setup_classroom_exercise.R")
```
3. Launch survey on local server or open `student_survey.html` in browser
4. Students complete survey on their devices (10-15 min)
5. Run instructor dashboard:
```r
source("instructor_dashboard.R")
```
6. Discuss results with class (25-30 min)

**Detailed instructions:** See `README_classroom.md`

## Learning Objectives

Students will:
1. Understand how conjoint analysis measures preferences
2. Calculate attribute importance and willingness-to-pay
3. Connect labor economics theory to HR practice
4. Interpret trade-offs in compensation decisions
5. Evaluate business impact of total rewards investments

## Features

- **Interactive Survey:** Students make realistic job choice decisions
- **Real-Time Analysis:** Immediate results for class discussion
- **Business Metrics:** ROI, turnover costs, and efficient frontier analysis
- **Flexible Deployment:** Works in-person, hybrid, or online classes
- **No Special Software:** Runs in standard web browsers
- **Privacy-Focused:** No personal data collection, all anonymous

## Technical Details

**Survey Attributes:**
- Salary: $80K, $100K, $120K
- Training Budget: $0K, $2K, $5K per employee
- Manager Quality: Average vs Good
- Work Flexibility: Onsite, Hybrid, Remote

**Analysis Method:** Multinomial Logit (MNL) with simulation-based power analysis

**Sample Size:** Tested with classes of 15-50 students; minimum 10 recommended

## Educational Context

**Best For:**
- Graduate courses in Labor Economics
- HR Analytics courses
- Compensation & Benefits classes
- Organizational Behavior with quantitative focus
- Executive education programs

**Prerequisites:**
- Basic understanding of utility maximization
- Familiarity with labor market concepts
- No prior statistics beyond intro level

**Interdisciplinary Opportunities:**
- Co-teaching between Economics and Management
- Bridges theory and practice
- Demonstrates applied analytics

## Pedagogical Approach

This exercise follows evidence-based teaching practices:
- **Active Learning:** Students participate in realistic decision-making
- **Immediate Feedback:** See aggregated class results instantly
- **Peer Discussion:** Compare and debate preference patterns
- **Real-World Connection:** Links theory to organizational decisions
- **Data Literacy:** Interpret statistical outputs meaningfully

## Research Foundation

Based on:
- Slade et al. (2002) - Microsoft people investment optimization
- Mas & Pallais (2017, 2019) - Valuing alternative work arrangements
- Maestas et al. (2018) - Value of working conditions

## Citing This Resource

**APA Format:**
```
Castille, C. M., & Meder, M. (2025). Total Rewards Optimization: 
A Conjoint Analysis Classroom Exercise [Open Educational Resource]. 
Open Science Framework. https://doi.org/10.17605/OSF.IO/XXXXX
```

**BibTeX:**
```bibtex
@misc{castille2025conjoint,
  title={Total Rewards Optimization: A Conjoint Analysis Classroom Exercise},
  author={Castille, Christopher M. and Meder, Martin},
  year={2025},
  publisher={Open Science Framework},
  doi={10.17605/OSF.IO/XXXXX},
  url={https://osf.io/XXXXX/}
}
```

## License

This work is licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).

You are free to:
- **Share:** Copy and redistribute in any medium or format
- **Adapt:** Remix, transform, and build upon the material for any purpose

Under the following terms:
- **Attribution:** You must give appropriate credit and indicate if changes were made

## Support and Feedback

**Questions?** Contact:
- Dr. Christopher Castille: christopher.castille@nicholls.edu
- GitHub Issues: [Open an issue](https://github.com/ccastillec/website/issues)

**Using this in your course?** We'd love to hear about it! Please share:
- Your experience and any modifications
- Student feedback
- Suggestions for improvement

## Contributing

We welcome contributions! Please see `CONTRIBUTING.md` for guidelines.

Areas where we'd appreciate help:
- Translations to other languages
- Alternative attribute/level sets for different contexts
- Integration with learning management systems
- Additional analysis visualizations

## Acknowledgments

- **Inspiration:** Slade et al.'s (2002) Microsoft study
- **Theoretical Foundation:** Labor economics research on job preferences
- **Technical Support:** R community and Shiny developers
- **Students:** Graduate students at Nicholls State University who piloted this exercise
- **AI Assistance:** Development assisted by AI tools (Claude 3.5 Sonnet) for coding and documentation

## Version History

- **v1.0 (October 2025):** Initial public release
  - Complete survey instrument
  - Analysis pipeline
  - Teaching materials
  - IRB documentation

## Related Resources

- [Sawtooth Software - CBC Tutorials](https://sawtoothsoftware.com/)
- [R mlogit package documentation](https://cran.r-project.org/package=mlogit)
- [WorldatWork Total Rewards Resources](https://www.worldatwork.org/)

## Keywords

conjoint analysis, discrete choice, total rewards, compensation, benefits, labor economics, HR analytics, people analytics, classroom exercise, open educational resource, graduate education, interdisciplinary teaching

---

**Maintained by:** Dr. Christopher Castille, Nicholls State University  
**Last Updated:** October 8, 2025  
**DOI:** [Pending OSF registration]


