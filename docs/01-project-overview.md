# Project Overview

## Title

Exception-Based Inventory Alert System using SAP ABAP

## Problem

Standard SAP stock views show inventory quantities, but they do not automatically tell a user whether the situation is operationally risky. Inventory controllers still need to inspect the data manually to identify:

- Low stock that may disrupt operations
- Excess stock that increases holding cost
- Stock that has not moved for a long time

For a capstone project, this creates a strong business case for a custom ABAP report that transforms raw stock data into decision-support output.

## Solution

This project implements an executable ABAP report that:

1. Accepts selection criteria such as material, plant, and storage location.
2. Reads inventory data from SAP standard tables.
3. Applies threshold-based exception logic.
4. Calculates a movement-based risk signal where applicable.
5. Displays the final analysis in a sortable and filterable ALV output.

## Key Features

- User-driven selection screen
- Open SQL joins against SAP standard tables
- Rule-based stock classification
- Recommendation text for each alert
- ALV report output with business-friendly columns
- ABAP Unit tests for classification behavior

## Intended Users

- Inventory controller
- Procurement analyst
- Plant operations user
- Warehouse user
- SAP MM/ABAP trainee for demonstration or viva

## Business Value

- Reduces manual review effort
- Highlights stock risk earlier
- Supports faster replenishment decisions
- Makes stock exceptions easier to present during review meetings

