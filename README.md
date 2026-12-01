DFF Verification Using SystemVerilog Interface and Class

**Description:**
Verification of a D Flip-Flop (DFF) using a SystemVerilog testbench with an interface, transaction class, random stimulus generation, reference model, and self-checking mechanism.

**Key Features:**
- Interface (`dff_if`) for DUT signal connections.
- Transaction class with randomized input (`rand bit din`).
- Random stimulus generation using `randomize()`.
- Reference model to predict expected output.
- Self-checking mechanism with PASS/FAIL counters.
- Active-low asynchronous reset verification.
- Mid-cycle reset testing.

**Verification Flow:**
1. Initialize clock, reset, and input.
2. Generate randomized input transactions.
3. Apply inputs to the DUT.
4. Compare DUT output with reference output.
5. Test asynchronous reset.
6. Display final PASS/FAIL results.

**Tools:** SystemVerilog, QuestaSim / ModelSim / EDA Playground

**Concepts Practiced:** Interfaces, Classes, Randomization, Tasks, Reference Models, Self-Checking Testbenches.
