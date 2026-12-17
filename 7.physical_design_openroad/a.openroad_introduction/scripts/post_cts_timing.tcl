
# Stage 7D - Post-CTS timing analysis

source scripts/cts.tcl

# Analyze timing with the clock tree
estimate_parasitics -placement

# Check timing constraints
check_setup -verbose

# Generate setup timing report
tee -file reports/post_cts_timing.rpt {
    report_checks \
        -path_delay max \
        -format full_clock_expanded \
        -group_path_count 10
}

# Generate hold timing report
tee -file reports/post_cts_hold.rpt {
    report_checks \
        -path_delay min \
        -format full_clock_expanded \
        -group_path_count 10
}

write_db results/register_bank_post_cts.odb

puts "Post-CTS timing analysis completed."
