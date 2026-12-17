
# Stage 7D - Hold timing repair

# Rebuild the design and clock tree
source scripts/cts.tcl

# Estimate parasitics
estimate_parasitics -placement

# Report hold violations before repair
tee -file reports/hold_before_repair.rpt {
    report_checks \
        -path_delay min \
        -format full_clock_expanded \
        -group_path_count 10
}

# Repair hold violations
repair_timing -hold

# Legalize any inserted buffers
detailed_placement

# Re-estimate parasitics
estimate_parasitics -placement

# Report hold timing after repair
tee -file reports/hold_after_repair.rpt {
    report_checks \
        -path_delay min \
        -format full_clock_expanded \
        -group_path_count 10
}

# Report setup timing after repair
tee -file reports/setup_after_repair.rpt {
    report_checks \
        -path_delay max \
        -format full_clock_expanded \
        -group_path_count 10
}

# Save repaired design
write_def results/register_bank_hold_repaired.def
write_db results/register_bank_hold_repaired.odb

puts "Hold repair completed."
