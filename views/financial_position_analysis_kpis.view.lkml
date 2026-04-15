view: financial_position_analysis_kpis {
  # Business Domain: Financial Position Analysis
  # Generated from Business Requirements Document
  sql_table_name: `dataplatr-sandbox.oracle_gl.gl_balances` ;;

  #----------------------------------------------------------------
  #--- HIDDEN KEYS
  #----------------------------------------------------------------

  dimension: pk {
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.pkcol ;;
  }

  dimension: code_combination_id {
    type: number
    hidden: yes
    description: "Hidden key for joining to gl_code_combinations."
    sql: ${TABLE}.code_combination_id ;;
  }

  dimension: ledger_id {
    type: number
    hidden: yes
    description: "Hidden key for joining to gl_ledgers."
    sql: ${TABLE}.ledger_id ;;
  }

  #----------------------------------------------------------------
  #--- KPIS / MEASURES
  #----------------------------------------------------------------

  measure: net_movement {
    group_label: "Financial Position KPIs"
    label: "Net Movement"
    description: "The net change in an account's balance over a period, calculated as the difference between total debits and total credits."
    type: number
    sql: SUM(${TABLE}.period_net_dr) - SUM(${TABLE}.period_net_cr) ;;
    value_format_name: usd
  }

  measure: ending_balance {
    group_label: "Financial Position KPIs"
    label: "Ending Balance"
    description: "The closing balance of an account for a given period."
    type: number
    sql: SUM(${TABLE}.begin_balance_dr - ${TABLE}.begin_balance_cr + ${TABLE}.period_net_dr - ${TABLE}.period_net_cr) ;;
    value_format_name: usd
  }

  measure: actual_amount {
    group_label: "Budget vs. Actuals KPIs"
    label: "Actual Amount"
    description: "The total actuals amount for a given account and period."
    type: sum
    sql: CASE WHEN ${actual_flag} = 'A' THEN ${TABLE}.period_net_dr - ${TABLE}.period_net_cr ELSE 0 END ;;
    value_format_name: usd
  }

  measure: budget_amount {
    group_label: "Budget vs. Actuals KPIs"
    label: "Budget Amount"
    description: "The total budgeted amount for a given account and period."
    type: sum
    sql: CASE WHEN ${actual_flag} = 'B' THEN ${TABLE}.period_net_dr - ${TABLE}.period_net_cr ELSE 0 END ;;
    value_format_name: usd
  }

  measure: budget_variance {
    group_label: "Budget vs. Actuals KPIs"
    label: "Budget Variance"
    description: "The difference between the Actual Amount and the Budget Amount."
    type: number
    sql: ${actual_amount} - ${budget_amount} ;;
    value_format_name: usd
  }

  measure: variance_percentage {
    group_label: "Budget vs. Actuals KPIs"
    label: "Variance %"
    description: "The budget variance expressed as a percentage of the total budget."
    type: number
    sql: SAFE_DIVIDE(${budget_variance}, ${budget_amount}) ;;
    value_format_name: percent_2
  }

  #----------------------------------------------------------------
  #--- DIMENSIONS
  #----------------------------------------------------------------

  dimension_group: last_updated {
    group_label: "Time"
    label: "Last Updated"
    description: "Date the balance record was last updated."
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_update_date ;;
  }

  dimension: period_name {
    group_label: "Time"
    label: "Period Name"
    type: string
    description: "The accounting period name, e.g., 'JAN-23'."
    sql: ${TABLE}.period_name ;;
  }

  dimension: actual_flag {
    label: "Balance Type"
    description: "The type of balance: A (Actual), B (Budget), or E (Encumbrance)."
    type: string
    sql: ${TABLE}.actual_flag ;;
  }

  dimension: currency_code {
    label: "Currency"
    type: string
    sql: ${TABLE}.currency_code ;;
  }

  # --- Dimensions from Joined Views ---
  # These dimensions are defined here for business user convenience.
  # The joins to gl_code_combinations and gl_ledgers should be defined in the model file.

  dimension: account_segment_1_company {
    group_label: "Chart of Accounts"
    label: "Company (Segment 1)"
    type: string
    sql: ${gl_code_combinations.segment1} ;;
  }

  dimension: account_segment_2_cost_center {
    group_label: "Chart of Accounts"
    label: "Cost Center (Segment 2)"
    type: string
    sql: ${gl_code_combinations.segment2} ;;
  }

  dimension: account_segment_3_natural_account {
    group_label: "Chart of Accounts"
    label: "Natural Account (Segment 3)"
    type: string
    sql: ${gl_code_combinations.segment3} ;;
  }

  dimension: account_segment_4 {
    group_label: "Chart of Accounts"
    label: "Account Segment 4"
    type: string
    sql: ${gl_code_combinations.segment4} ;;
  }

  dimension: account_description {
    group_label: "Chart of Accounts"
    label: "Account Description"
    type: string
    sql: ${gl_code_combinations.description} ;;
  }

  dimension: ledger_name {
    group_label: "Ledger Details"
    label: "Ledger Name"
    type: string
    sql: ${gl_ledgers.name} ;;
  }

  dimension: ledger_short_name {
    group_label: "Ledger Details"
    label: "Ledger Short Name"
    type: string
    sql: ${gl_ledgers.short_name} ;;
  }

  dimension: period_set_name {
    group_label: "Ledger Details"
    label: "Fiscal Calendar"
    type: string
    sql: ${gl_ledgers.period_set_name} ;;
  }
}