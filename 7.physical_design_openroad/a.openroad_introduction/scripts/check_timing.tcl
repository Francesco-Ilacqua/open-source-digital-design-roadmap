
# Stage 7D - Pre-CTS timing analysis

source scripts/placement.tcl

# Load timing constraints
read_sdc constraints/register_bank.sdc

# Estimate parasitics from placement
estimate_parasitics -placement

# Check timing constraint consistency
check_setup -verbose

# # Generate timing report
set report_file [open reports/pre_cts_timing.rpt w]
 
# redirect -file reports/pre_cts_timing.rpt {
#     report_checks \
#         -path_delay max \
#         -format full_clock_expanded \
#         -group_path_count 10
# }

# Generate timing report
tee -file reports/pre_cts_timing.rpt {
    report_checks \
        -path_delay max \
        -format full_clock_expanded \
        -group_path_count 10
}

close $report_file

# Save design database
write_db results/register_bank_pre_cts.odb

puts "Pre-CTS timing analysis completed."
