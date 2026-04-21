# Test Scenarios

## ABAP Unit Coverage

The report source includes ABAP Unit tests for the classification logic.

Covered cases:

- Understock classification
- Overstock classification
- No-movement classification
- Normal classification

## Manual Test Cases

### Test 1: Understock

- Input stock less than `P_MIN`
- Expected result: `UNDERSTOCK`
- Expected recommendation: reorder or replenish stock

### Test 2: Overstock

- Input stock greater than `P_MAX`
- Expected result: `OVERSTOCK`
- Expected recommendation: review excess inventory

### Test 3: No-Movement Risk

- Positive stock exists
- Last movement date is older than the cutoff date
- Expected result: `NO_MOVEMENT_RISK`

### Test 4: Normal

- Stock is between minimum and maximum
- Last movement is recent
- Expected result: `NORMAL`

### Test 5: Input Validation

- Set `P_MIN > P_MAX`
- Expected result: error on selection screen

### Test 6: No Data Found

- Use filters with no matching inventory
- Expected result: information message and no ALV output

## What to Show in Viva

- Selection screen
- Open SQL table usage
- Classification rule order
- ABAP Unit methods
- ALV output columns and recommendations

