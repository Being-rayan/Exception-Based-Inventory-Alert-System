# Exception-Based Inventory Alert System using SAP ABAP

This repository contains a GitHub-ready capstone implementation of the project described in the PDF report: an SAP ABAP report that detects abnormal inventory situations and displays them in an ALV output.

The project is designed for a training or capstone SAP system and focuses on a custom executable report that:

- Reads material stock by plant and storage location
- Flags understock and overstock conditions using user-defined thresholds
- Optionally identifies no-movement risk using latest material document posting dates
- Displays the results in an interactive ALV report
- Includes ABAP Unit tests for the core classification logic

## Repository Structure

```text
Exception-Based-Inventory-Alert-System/
|- README.md
|- .gitignore
|- SUBMISSION_CHECKLIST.md
|- assets/
|  |- exports/
|  |  `- .gitkeep
|  `- screenshots/
|     `- README.md
|- docs/
|  |- 01-project-overview.md
|  |- 02-technical-design.md
|  |- 03-deployment-guide.md
|  |- 04-test-scenarios.md
|  |- 05-report-alignment.md
|  `- 06-github-upload-guide.md
|- submission/
|  `- 2330039_Rayan_SAP_ABAP.pdf
|- samples/
|  `- demo_scenarios.csv
`- src/
   `- zinv_exception_inventory_alert.prog.abap
```

## Main SAP Object

- Report name: `ZINV_EXCEPTION_INVENTORY_ALERT`
- Type: Executable ABAP report

## Functional Scope

The report supports the following use cases:

- Plant-wise and storage-location-wise inventory analysis
- Material-level stock exception detection
- Recommendation generation for inventory action
- ALV-based reporting suitable for screenshots and viva explanation

Alert categories implemented:

- `UNDERSTOCK`
- `OVERSTOCK`
- `NO_MOVEMENT_RISK`
- `NORMAL`

## SAP Tables Used

- `MARA`: General material master data
- `MAKT`: Material descriptions
- `MARC`: Plant-specific material data
- `MARD`: Storage-location stock data
- `MSEG` and `MKPF`: Material document items and headers for latest movement date

## What Makes This Repo Better Than the Original PDF-Only Submission

- The PDF described a concept; this repository provides the actual ABAP implementation.
- The classification logic in code now matches the project narrative more closely.
- The report includes ABAP Unit coverage for the business-rule engine.
- The documentation is separated into overview, technical design, deployment, and testing.

## Import and Run

Follow [docs/03-deployment-guide.md](docs/03-deployment-guide.md) to create the report in SAP GUI or ABAP Development Tools.

## Upload Workflow

- GitHub repository content: upload the full folder [Exception-Based-Inventory-Alert-System](.</>)
- Project ZIP for the form: use the packaged archive generated from this folder
- PDF documentation: the current report is also included under [submission/2330039_Rayan_SAP_ABAP.pdf](submission/2330039_Rayan_SAP_ABAP.pdf)

Before final submission, complete the checklist in [SUBMISSION_CHECKLIST.md](SUBMISSION_CHECKLIST.md).

## Important Note

This repository is written to be realistic and defensible in a capstone setting, but it still depends on the SAP system where you import it:

- Table availability and field behavior can differ between ECC and S/4HANA systems.
- The no-movement logic uses `MSEG` and `MKPF`, which are typical in classic ABAP training landscapes.
- If your system has a different material document model, only the last-movement query may need adjustment.

## Suggested GitHub Repository Name

`exception-based-inventory-alert-system-abap`
