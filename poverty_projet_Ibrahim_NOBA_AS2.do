/*******************************************************************************************
*                                                                                          *
*				         ███████╗███╗   ██╗███████╗ █████╗ ███████╗                        *
*				         ██╔════╝████╗  ██║██╔════╝██╔══██╗██╔════╝                        *
*				         █████╗  ██╔██╗ ██║███████╗███████║█████╗                          *
*				         ██╔══╝  ██║╚██╗██║╚════██║██╔══██║██╔══╝                          *
*				         ███████╗██║ ╚████║███████║██║  ██║███████╗                        *
*				         ╚══════╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝╚══════╝                        *
*				                                                                           *
*   École Nationale de la Statistique et de l'Analyse Économique (ENSAE – Pierre NDIAYE)   *
*    ────────────────────────────────────────────────────────────────────────────────      *
*                                                                                          *
*     ┌────────────────────────────────────────────────────────────────────────────┐       *   
*     │                     ECONOMIC DEVELOPMENT & POVERTY ANALYSIS                │       *   
*     │                         Project: Cash Transfers and Poverty                │       *   
*     │                         Dataset: EHCVM 2018 – Senegal                      │       *   
*     │                         Author : Poko Ibrahim NOBA                         │       *   
*     │                         Academic Year : 2024–2025                          │       *   
*     └────────────────────────────────────────────────────────────────────────────┘       *
*                                                                                          *
*                                                                                          *
********************************************************************************************/


// ╔══════════════════════════════════════════════════════════════════╗
// ║    PART 1 – DATA PREPARATION AND AGING TO 2022 CONDITIONS        ║
// ║     Load, generate indicators, and simulate 2022 context         ║
// ╚══════════════════════════════════════════════════════════════════╝

// === Set working directory ===
copy "https://drive.google.com/uc?export=download&id=1iVfEq0lJKLvAWSCnXAx0f2F0M-KtIgag" "ehcvm_individu_SEN2018.dta", replace

copy "https://drive.google.com/uc?export=download&id=19psNtNwrD2PtCWVl9pylwPaZwFZQO6Gp" "ehcvm_welfare_SEN2018.dta", replace


// === Initialize Excel export (overwrite if file exists) ===
putexcel set "poverty_indicators.xlsx", sheet("indicators_2018_2023") replace

putexcel A2 = ("Années") B2 = ("P0") C2 = ("P1") D2 = ("P2") E2 = ("Gini")

// === Load individual-level dataset ===
use "ehcvm_individu_SEN2018", clear

// === Generate scenario dummy variables ===
gen bebe     = cond(age < 2, 1, 0)     // Child under 2
gen under5   = cond(age < 5, 1, 0)     // Child under 5
gen under18  = cond(age < 18, 1, 0)     // Child under 18
gen elder    = cond(age > 65, 1, 0)     // Elderly member
gen handicap = cond(handit == 1, 1, 0)  // Disabled member

// === Aggregate counts at household level ===
bysort hhid: egen n_bebe     = sum(bebe)
bysort hhid: egen n_under5   = sum(under5)
bysort hhid: egen n_under18  = sum(under18)
bysort hhid: egen n_elder    = sum(elder)
bysort hhid: egen n_handicap = sum(handit)

// === Keep relevant variables and save scenario base ===
keep hhid n_bebe n_under5 n_under18 n_elder n_handicap lien
save scenarios, replace

// === Merge with household welfare data ===
merge m:1 hhid using ehcvm_welfare_SEN2018
drop _merge

// === Keep only household heads ===
keep if lien == 1

// === Save clean dataset for scenario simulations (2018 baseline) ===
save "base_pauvreté_scena_2018", replace

// === Simulate 2023 conditions (data aging) ===
use "base_pauvreté_scena_2018", clear

// === Preserve original per capita consumption ===
gen pcexp_h = pcexp   

// === Drop existing pcexp variable (if needed) ===
capture drop pcexp    

// === Recalculate per capita consumption ===
gen pcexp = dtot / (hhsize * def_spa * def_temp)   

// === Adjust weights for population growth ===
replace hhweight = 1.153 * hhweight

// === Update poverty line for inflation ===
replace zref = zref * 1.235

// === Update income for per capita GDP growth ===
replace pcexp = 1.258 * pcexp

// === Save the aged dataset for 2022 scenario simulations ===
save "base_pauvreté_2023", replace


// ╔════════════════════════════════════════════════════════════════════════════╗
// ║                POVERTY AND INEQUALITY INDICATORS FOR 2018                  ║
// ║       Calculation of FGT indices (P0, P1, P2) and Gini coefficient         ║
// ╚════════════════════════════════════════════════════════════════════════════╝

// === Load household welfare dataset (2018) ===
use "ehcvm_welfare_SEN2018", clear

putexcel A3 = ("2018")

// ╭──────────────────────────────────────────────╮
// │            FGT indices Calculation           │
// ╰──────────────────────────────────────────────╯

// === Preserve original per capita consumption ===
gen pcexp_h = pcexp   

// === Drop existing pcexp variable (if needed) ===
capture drop pcexp    

// === Recalculate per capita consumption ===
gen pcexp = dtot / (hhsize * def_spa * def_temp)   

// === Welfare deficit (poverty gap relative to poverty line) ===
gen dif = zref - pcexp

// === Foster-Greer-Thorbecke (FGT) poverty indicators ===
gen p0 = 100 * (dif > 0)                // P0: poverty incidence

sum p0 [iw = hhweight*hhsize]               
local fgt_0 = r(mean)        
putexcel B3 =  `fgt_0'          

gen p1 = (dif / zref) * p0              // P1: poverty gap index
sum p1 [iw = hhweight*hhsize]               
local fgt_1 = r(mean)      
putexcel C3 =  `fgt_1'     

gen p2 = ((dif / zref)^2) * p0          // P2: severity of poverty
sum p2 [iw = hhweight*hhsize]               
local fgt_2 = r(mean)      
putexcel D3 =  `fgt_2'    

// === Summary statistics with sampling weights ===
tabstat p0 p1 p2 [aw = hhweight * hhsize]


// ╭──────────────────────────────────────────────╮
// │         Gini Coefficient Calculation         │
// ╰──────────────────────────────────────────────╯

* === STEP 1: Sort by income or consumption variable ===
sort pcexp

* === STEP 2: Compute adjusted household weight (weight × household size) ===
gen hhweight_1 = hhweight * hhsize

* === STEP 3: Compute cumulative household weights ===
gen cumw = sum(hhweight_1)

* === STEP 4: Calculate total household weight ===
sum hhweight_1
scalar totalW = r(sum)

* === STEP 5: Compute relative and cumulative weight shares ===
gen wfrac = hhweight_1 / totalW
gen cumwfrac = cumw / totalW

* === STEP 6: Compute weighted income (or expenditure) ===
gen winc = hhweight_1 * pcexp
gen cumwinc = sum(winc)

* === STEP 7: Calculate total weighted income ===
sum winc
scalar total_income = r(sum)

* === STEP 8: Compute Lorenz curve ordinate (Y-axis) ===
gen Lor = cumwinc / total_income

* === STEP 9: Compute lagged Lorenz values for trapezoid method ===
gen LagLor = Lor[_n-1] if _n > 1
replace LagLor = 0 if _n == 1

* === STEP 10: Compute differences in population share (X-axis) ===
gen dX = cumwfrac - cumwfrac[_n-1]
replace dX = cumwfrac if _n == 1

* === STEP 11: Calculate trapezoid areas between Lorenz points ===
gen trapeze = dX * (Lor + LagLor)

* === STEP 12: Sum trapezoid areas to get Lorenz curve area ===
sum trapeze
scalar A = r(sum)

* === STEP 13: Calculate the Gini Index ===
scalar Gini_ind = 1 - A
display "Gini index = " Gini_ind

* === STEP 14: Export Gini value to Excel ===
local gini = Gini_ind      
putexcel E3 =  `gini' 

* === STEP 15: Save baseline indicators for 2018 ===
save "indicateurs_2018", replace


// ╔════════════════════════════════════════════════════════════════════════════════════════════════╗
// ║    PART 2 – CASH TRANSFER SCENARIOS (1 to 8)                                                   ║
// ║     Detailed simulation of the effects of targeted transfers on poverty and inequality         ║
// ╚════════════════════════════════════════════════════════════════════════════════════════════════╝

use "base_pauvreté_2023", clear

putexcel set "poverty_indicators.xlsx", sheet("Scenario") modify

* === Table headers ===
putexcel A3 = ("Scenario") B3 = ("P0") C3 = ("P1") D3 = ("P2") E3 = ("Gini") F3 = ("Cost (FCFA)") G3 = ("Per of GDP (%)")

* === Define conditions for each scenario ===
local cond1 1
local cond2 milieu == 2
local cond3 n_bebe >= 1
local cond4 n_bebe >= 1 & milieu == 2
local cond5 n_under5 >= 1
local cond6 n_under18 >= 1
local cond7 n_elder >= 1
local cond8 n_handicap >= 1

* === Loop over the 8 scenarios ===
forvalues s = 1/8 {

    * Load the condition
    local cond = "`cond`s''"
    di "Processing scenario `s' with condition: `cond'"

    * Adjusted consumption
    gen pcexp_`s' = pcexp
    replace pcexp_`s' = pcexp + (100000 / (hhsize * def_spa * def_temp)) if `cond'

    * FGT calculations
    gen dif_`s' = zref - pcexp_`s'
    gen p0_`s' = 100 * (dif_`s' > 0)
    gen p1_`s' = (dif_`s' / zref) * (p0_`s' > 0)*100
    gen p2_`s' = ((dif_`s' / zref)^2) * (p0_`s' > 0)*100

    sum p0_`s' [iw = hhweight * hhsize], meanonly
    local fgt0 = r(mean)

    sum p1_`s' [iw = hhweight * hhsize], meanonly
    local fgt1 = r(mean)

    sum p2_`s' [iw = hhweight * hhsize], meanonly
    local fgt2 = r(mean)

    * Manual Gini calculation
    sort pcexp_`s'
    gen w_`s' = hhweight * hhsize
    gen cumw_`s' = sum(w_`s')
    sum w_`s', meanonly
    scalar W_`s' = r(sum)
    gen wfrac_`s' = w_`s' / W_`s'
    gen cumwfrac_`s' = cumw_`s' / W_`s'
    gen winc_`s' = w_`s' * pcexp_`s'
    gen cumwinc_`s' = sum(winc_`s')
    sum winc_`s', meanonly
    scalar inc_`s' = r(sum)
    gen Lor_`s' = cumwinc_`s' / inc_`s'
    gen LagLor_`s' = Lor_`s'[_n-1] if _n > 1
    replace LagLor_`s' = 0 if _n == 1
    gen dX_`s' = cumwfrac_`s' - cumwfrac_`s'[_n-1]
    replace dX_`s' = cumwfrac_`s' if _n == 1
    gen trapeze_`s' = dX_`s' * (Lor_`s' + LagLor_`s')
    sum trapeze_`s', meanonly
    scalar A_`s' = r(sum)
    scalar Gini_`s' = 1 - A_`s'
    local gini = scalar(Gini_`s')

    * Total cost calculation
    gen cout_u_`s' = 100000 * hhweight if `cond'
    replace cout_u_`s' = 0 if !(`cond')
    egen cout_`s' = total(cout_u_`s')
    sum cout_`s', meanonly
    local cout = r(mean)

    local per_gdp = (r(mean)/18619500000000)*100

    * Export to Excel (row s+3)
    local row = `s' + 3
    putexcel A`row' = ("Scenario `s'")
    putexcel B`row' = `fgt0'
    putexcel C`row' = `fgt1'
    putexcel D`row' = `fgt2'
    putexcel E`row' = `gini'
    putexcel F`row' = `cout', nformat("0")     
    putexcel G`row' = `per_gdp'
}



// ╔══════════════════════════════════════════════════════════════════════════════════════╗
// ║    TOTAL COSTS & GDP SHARE PER SCENARIO                                              ║
// ║     Graphical representation of absolute and relative costs (% of GDP in 2023)       ║
// ╚══════════════════════════════════════════════════════════════════════════════════════╝



/* ───────────────────────────────────────────────────────────────
   STEP 1: Compute total costs for each scenario
   Goal: compare the budgetary burden of each policy
   ─────────────────────────────────────────────────────────────── */
preserve

// Keep only scenario cost variables
keep cout_1 cout_2 cout_3 cout_4 cout_5 cout_6 cout_7 cout_8

// Generate a dummy ID for reshaping
gen id = _n

// Reshape from wide to long format
reshape long cout_, i(id) j(scenario)

// Drop extra reshaped lines
drop if id > 1

// Define scenario labels
label define scenar 1 "Universal" ///
                    2 "Rural" ///
                    3 "Under 2 years" ///
                    4 "Under 2 rural" ///
                    5 "Under 5 years" ///
                    6 "Under 18 years" ///
                    7 "Over 65 years" ///
                    8 "Disabled"
label values scenario scenar

// Display cost table
list scenario cout_, clean noobs

// 📊 Graph: Total cost per scenario (in FCFA)
graph bar cout_, over(scenario, sort(1) descending label(angle(30) labsize(vsmall))) ///
    blabel(bar, format(%12.0gc)) ///
    bar(1, color(eltblue)) ///
    title("Coût total par scénario de transfert (FCFA)") ///
    ylabel(, angle(horizontal) labsize(vsmall) format(%12.0gc)) ///
    legend(off) ///
    name(fig1, replace) ///
		 scheme(s1mono)

restore


/* ───────────────────────────────────────────────────────────────
   STEP 2: Compute the cost share relative to GDP
   Goal: visualize economic weight of each measure
   ─────────────────────────────────────────────────────────────── */
preserve

// Keep only the cost variables
keep cout_1 cout_2 cout_3 cout_4 cout_5 cout_6 cout_7 cout_8

// Define estimated GDP for 2023 (official source)
gen GDP_2023 = 18619500000000

// Compute share of cost relative to GDP per scenario
foreach i in 1 2 3 4 5 6 7 8 {
    gen prop_`i' = (cout_`i' / GDP_2023) * 100
}

// Create a dummy ID for reshaping
gen id = _n

// Reshape to long format
reshape long prop_, i(id) j(scenario)

// Drop reshaped extra line
drop if id > 1

// Apply scenario labels
label define scenar 1 "Universal" ///
                    2 "Rural" ///
                    3 "Under 2 years" ///
                    4 "Under 2 rural" ///
                    5 "Under 5 years" ///
                    6 "Under 18 years" ///
                    7 "Over 65 years" ///
                    8 "Disabled"
label values scenario scenar

// Display GDP share results
list scenario prop_, clean noobs

// 📊 Graph: GDP share absorbed by each scenario

	graph bar prop_, over(scenario, sort(1) descending label(angle(30) labsize(vsmall))) ///
    blabel(bar, format(%4.2f) size(small)) ///
    bar(1, color(eltblue)) ///
    title("Percentage of GDP per Transfer Scenario") ///
    ytitle("Percent of GDP", size(small)) ///
    ylabel(, angle(horizontal) labsize(vsmall) format(%4.2f)) ///
    legend(off) ///
    name(fig2, replace) ///
		 scheme(s1mono)

restore

// Save for future analysis
save "resultats_scenario", replace

// ════════════════════════════════════════════════════════════════════════════════════════
// === END OF CASH TRANSFER SCENARIOS (SCENARIOS 1 TO 8)
//     All poverty, inequality and cost indicators have been successfully computed.
// ════════════════════════════════════════════════════════════════════════════════════════



// ╔═════════════════════════════════════════════════════════════════════════════════════╗
// ║      Part 3 : POVERTY & INEQUALITY INDICATORS – YEAR 2023                           ║
// ║      Application of FGT poverty measures and Gini index to projected data           ║
// ╚═════════════════════════════════════════════════════════════════════════════════════╝

// === Load the 2023 adjusted poverty database ===
use "base_pauvreté_2023", clear

putexcel set "poverty_indicators.xlsx", sheet("indicators_2018_2023") modify

putexcel A4 = ("2023")
// ───────────────────────────────────────────────
//  CONSUMPTION DEFICIT (relative to poverty line)
// ───────────────────────────────────────────────
gen dif = zref - pcexp            // Difference between poverty line and per capita consumption

// ───────────────────────────────────────────────
//  FGT POVERTY MEASURES
// ───────────────────────────────────────────────
gen p0_2023 = 100 * (dif > 0)             // P0: Headcount ratio (incidence of poverty)
sum p0_2023 [iw = hhweight*hhsize]               
local fgt_0_2023 = r(mean)        
putexcel B4 =  `fgt_0_2023' 

gen p1_2023 = (dif / zref) * p0_2023     // P1: Poverty gap (depth)
sum p1_2023 [iw = hhweight*hhsize]               
local fgt_1_2023 = r(mean)     
putexcel C4 =  `fgt_1_2023'    

gen p2_2023 = ((dif / zref)^2) * p0_2023  // P2: Poverty severity (squared gap)
sum p2_2023 [iw = hhweight*hhsize]               
local fgt_2_2023 = r(mean)      
putexcel D4 =  `fgt_2_2023'

// ───────────────────────────────────────────────
//  SUMMARY TABLE OF POVERTY INDICATORS
// ───────────────────────────────────────────────
tabstat p0_2023 p1_2023 p2_2023 [aw = hhweight * hhsize]


// ╭──────────────────────────────────────────────╮
// │         Gini Coefficient Calculation         │
// ╰──────────────────────────────────────────────╯

* === STEP 1: Sort by income or consumption variable ===
sort pcexp

* === STEP 2: Compute adjusted household weight (weight × household size) ===
gen hhweight_1 = hhweight * hhsize

* === STEP 3: Compute cumulative household weights ===
gen cumw = sum(hhweight_1)

* === STEP 4: Calculate total household weight ===
sum hhweight_1
scalar totalW = r(sum)

* === STEP 5: Compute relative and cumulative weight shares ===
gen wfrac = hhweight_1 / totalW
gen cumwfrac = cumw / totalW

* === STEP 6: Compute weighted income (or expenditure) ===
gen winc = hhweight_1 * pcexp
gen cumwinc = sum(winc)

* === STEP 7: Calculate total weighted income ===
sum winc
scalar total_income = r(sum)

* === STEP 8: Compute Lorenz curve ordinate (Y-axis) ===
gen Lor = cumwinc / total_income

* === STEP 9: Compute lagged Lorenz values for trapezoid method ===
gen LagLor = Lor[_n-1] if _n > 1
replace LagLor = 0 if _n == 1

* === STEP 10: Compute differences in population share (X-axis) ===
gen dX = cumwfrac - cumwfrac[_n-1]
replace dX = cumwfrac if _n == 1

* === STEP 11: Calculate trapezoid areas between Lorenz points ===
gen trapeze = dX * (Lor + LagLor)

* === STEP 12: Sum trapezoid areas to get Lorenz curve area ===
sum trapeze
scalar A = r(sum)

* === STEP 13: Calculate the Gini Index ===
scalar Gini_ind = 1 - A
display "Gini index = " Gini_ind

* === STEP 14: Export Gini value to Excel ===
local gini = Gini_ind      
putexcel E4 =  `gini' 

//  Save all 2022 poverty indicators
save "indicateurs_2023", replace


// ╭──────────────────────────────────────────────╮
// │ FGT indicator and gini coefficient by milieu │
// ╰──────────────────────────────────────────────╯

use "base_pauvreté_2023", clear

// === Poverty Line Deficit ===
gen dif = zref - pcexp

// === Loop over area: 1 = Urban, 2 = Rural ===
putexcel set "poverty_indicators.xlsx", sheet("indicators_2018_2023") modify

putexcel A7 = ("Area") B7 = ("FGT0_2023") C7 = ("FGT1_2023") D7 = ("FGT2_2023") E7 = ("Gini_2023")

putexcel set "poverty_indicators.xlsx", sheet("by milieu") modify

putexcel A4 = ("2023") A5 = ("2023") 

local row = 8
local row1 = 4
local row2 = 4

foreach zone in 1 2 {
    preserve
    keep if milieu == `zone'
    
    // Label for zone
    local area = cond(`zone' == 1, "Urban", "Rural")

    // === FGT Indicators ===
    gen p0_2023 = 100 * (dif > 0)
    sum p0_2023 [iw = hhweight * hhsize], meanonly
    local fgt0 = r(mean)

    gen p1_2023 = (dif / zref) * (dif > 0) * 100
    sum p1_2023 [iw = hhweight * hhsize], meanonly
    local fgt1 = r(mean)

    gen p2_2023 = ((dif / zref)^2) * (dif > 0) * 100
    sum p2_2023 [iw = hhweight * hhsize], meanonly
    local fgt2 = r(mean)

    // === Gini Calculation ===
    sort pcexp
    gen __weight = hhweight * hhsize
    gen __cumw = sum(__weight)
    sum __weight, meanonly
    scalar totalW = r(sum)
    
    gen __wfrac = __weight / totalW
    gen __cumwfrac = __cumw / totalW
    gen __winc = __weight * pcexp
    gen __cumwinc = sum(__winc)
    sum __winc, meanonly
    scalar total_inc = r(sum)

    gen __lor = __cumwinc / total_inc
    gen __laglor = __lor[_n-1]
    replace __laglor = 0 if _n == 1
    gen __dx = __cumwfrac - __cumwfrac[_n-1]
    replace __dx = __cumwfrac if _n == 1
    gen __trap = __dx * (__lor + __laglor)
    sum __trap, meanonly
    scalar gini = 1 - r(sum)
	
	
	  // === Export to Excel ===
	  
    putexcel set "poverty_indicators.xlsx", sheet("indicators_2018_2023") modify
  
    putexcel A`row' = "`area'" ///
             B`row' = `fgt0' ///
             C`row' = `fgt1' ///
             D`row' = `fgt2' ///
             E`row' = gini
	
	putexcel set "poverty_indicators.xlsx", sheet("by milieu") modify

	putexcel F`row2' = gini
	
	putexcel B`row1' = "`area'" ///
             C`row1' = `fgt0' ///
             D`row1' = `fgt1' ///
             E`row1' = `fgt2'
			 
    restore
	
    local row = `row' + 1
	local row1 = `row1' + 1
	local row2 = `row2' + 1
}


// ╔═════════════════════════════════════════════════════════════════════════════╗
// ║     PART 4 – SCENARIO EFFICIENCY CALCULATIONS                               ║
// ║       Measure of poverty reduction impact per unit of transfer cost         ║
// ╚═════════════════════════════════════════════════════════════════════════════╝

use "resultats_scenario", clear

putexcel set "poverty_indicators.xlsx", sheet("Scenario") modify

putexcel H3 = ("efficiency")

// === Merge with baseline 2023 indicators ===
merge 1:1 hhid using "indicateurs_2023"
drop _merge

// === Loop over all 8 scenarios to calculate efficiency ===
// Formula: efficiency = (P1_baseline - P1_scenario) / total_cost

foreach i in 1 2 3 4 5 6 7 8 {

* Moyenne pondérée de p1_2022
summarize p1_2023 [iw=hhweight*hhsize]
scalar mean_p1_2023 = r(mean)

* Moyenne pondérée de p1_1 (scénario 1)
summarize p1_`i' [iw=hhweight*hhsize]
scalar mean_p1_scen = r(mean)

* Moyenne du coût univ (supposé constant)
summarize cout_`i'
scalar cout_val = r(mean)

* // Compute efficiency
scalar efficiency_scen`i' = (mean_p1_2023 - mean_p1_scen) / cout_val

display "Efficacité scénario `i' = " efficiency_scen`i'

* Export in Excel (row s+3)
    local row = `i' + 3
    putexcel H`row' = efficiency_scen`i'
}

save "resultats_scenario_efficience", replace


// ╔══════════════════════════════════════════════════════════════════════════════════════════╗
// ║       PART 5 – URBAN/RURAL COMPARISON                                                    ║
// ║     Disaggregation of FGT indicators by location of residence                            ║
// ╚══════════════════════════════════════════════════════════════════════════════════════════╝

use "resultats_scenario_efficience", clear


// ╭──────────────────────────────────────────────╮
// │     FGT indicators by scenario and zone      │
// ╰──────────────────────────────────────────────╯

tabstat p0_2023 p1_2023 p2_2023 [aw = hhweight * hhsize], by (milieu)

* Open or modify Excel file and select the correct sheet
putexcel set "poverty_indicators.xlsx", sheet("by milieu") modify

* Write headers starting from R3 (row 3)
putexcel A3 = ("Scenario") B3 = ("Area") C3 = ("P0") D3 = ("P1") E3 = ("P2") F3 = ("Gini")

* Define scenario names
local scenames "Universal Rural Children<2 Children<2_Rural Children<5 Children<18 Elderly Disabled"

* Initialize row counter (start at row 4, just after header row)
local row = 6

* Loop through each scenario
forvalues i = 1/8 {
    * Extract scenario name
    local scenar_name : word `i' of `scenames'
    
    * Loop through both areas
    foreach z in 1 2 {
        
        * Assign area label
        local area = cond(`z' == 1, "Urban", "Rural")

        * Calculate FGT indicators
        sum p0_`i' [aw = hhweight * hhsize] if milieu == `z', meanonly
        local p0 = r(mean)

        sum p1_`i' [aw = hhweight * hhsize] if milieu == `z', meanonly
        local p1 = r(mean)*100

        sum p2_`i' [aw = hhweight * hhsize] if milieu == `z', meanonly
        local p2 = r(mean)*100
        
        * Export results starting from column R
        putexcel A`row' = "`scenar_name'"
        putexcel B`row' = "`area'"
        putexcel C`row' = `p0'
        putexcel D`row' = `p1'
        putexcel E`row' = `p2'
        
        * Increment row
        local row = `row' + 1
    }
}

// ╔══════════════════════════════════════════════════════════════════════════════════════════╗
// ║       PART 6 – URBAN/RURAL COMPARISON & REGIONAL INEQUALITY                              ║
// ║     Disaggregation of Gini index by location of residence                                ║
// ╚══════════════════════════════════════════════════════════════════════════════════════════╝

// ╭──────────────────────────────────────────────╮
// │     Gini index per scenario and zone         │
// ╰──────────────────────────────────────────────╯


* Set working directory and output Excel

* Write headers starting at row 30
putexcel F3 = "Gini"
local row = 6

* Loop over scenarios 1 to 8
forvalues s = 1/8 {
    
    * Loop over residential areas: 1 = Urban, 2 = Rural
    foreach z in 1 2 {
        
        preserve
        keep if milieu == `z'

        * Sort by scenario-specific expenditure
        sort pcexp_`s'

        * Weighted variables (unique name per scenario)
        gen __w = hhweight * hhsize
        gen __cumw = sum(__w)

        * Total weight
        sum __w, meanonly
        scalar W = r(sum)

        * Share of population
        gen __wfrac = __w / W
        gen __cumwfrac = __cumw / W

        * Weighted consumption
        gen __winc = __w * pcexp_`s'
        gen __cumwinc = sum(__winc)

        * Total income
        sum __winc, meanonly
        scalar Inc = r(sum)

        * Lorenz ordinate
        gen __Lor = __cumwinc / Inc

        * Lagged Lorenz
        gen __LagLor = __Lor[_n-1] if _n > 1
        replace __LagLor = 0 if _n == 1

        * Population share difference
        gen __dX = __cumwfrac - __cumwfrac[_n-1]
        replace __dX = __cumwfrac if _n == 1

        * Trapezoid area
        gen __trapeze = __dX * (__Lor + __LagLor)

        * Gini index
        sum __trapeze, meanonly
        scalar A = r(sum)
        scalar Gini = 1 - A
        local gini = Gini

        * Labels
        local area = cond(`z' == 1, "Urban", "Rural")

        * Export to Excel
        putexcel F`row' = `gini'

        restore
        local row = `row' + 1
    }
}


/*******************************************************************************************
*                                                                                          *
*                          ███████╗███╗   ██╗██████╗                                       *
*                          ██╔════╝████╗  ██║██╔══██╗                                      *
*                          █████╗  ██╔██╗ ██║██║  ██║                                      *
*                          ██╔══╝  ██║╚██╗██║██║  ██║                                      *
*                          ███████╗██║ ╚████║██████╔╝                                      *
*                          ╚══════╝╚═╝  ╚═══╝╚═════╝                                       *
*            ------------------------------------------------------                        *
*            ▪ End of Script – All processes completed successfully.                       *
*            ▪ Author : Poko Ibrahim NOBA – ENSAE 2024–2025                                *
*                                                                                          *
********************************************************************************************/

