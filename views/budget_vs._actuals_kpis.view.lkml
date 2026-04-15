view: budget_vs_actuals_kpis {
  # Business Domain: Budget vs. Actuals
  # Generated from Business Requirements Document
  # Primary Gold Table: gl_balances
  # Description: Enables comparison of actual spending and revenue against defined budgets to measure performance and variance.

  sql_table_name: `dataplatr-sandbox.oracle_gl.gl_balances` ;;

  # --------------------------------------------------------------------------------
  # Joins to bring in descriptive attributes
  # --------------------------------------------------------------------------------

  join: gl_code_combinations {
    type: left_outer
    relationship: many_to_one
    sql_on: ${budget_vs_actuals_kpis.code_combination_id} = ${gl_code_combinations.code_combination_id} ;;
  }

  join: gl_budget_versions {
    type: left_outer
    relationship: many_to_one
    sql_on: ${budget_vs_actuals_kpis.budget_version_id} = ${gl_budget_versions.budget_version_id} ;;
  }

  # --------------------------------------------------------------------------------
  # Dimensions
  # --------------------------------------------------------------------------------

  dimension: pkcol {
    primary_key: yes
    type: number
    sql: ${TABLE}.pkcol ;;
    hidden: yes
  }

  dimension: code_combination_id {
    type: number
    sql: ${TABLE}.code_combination_id ;;
    hidden: yes
  }

  dimension: budget_version_id {
    type: number
    sql: ${TABLE}.budget_version_id ;;
    hidden: yes
  }

  dimension_group: period {
    label: "Period Date"
    description: "The fiscal period for the balance record."
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      month_name,
      quarter,
      year
    ]
    sql: PARSE_DATE('%b-%y', ${TABLE}.period_name) ;;
  }

  dimension: period_name {
    label: "Period Name"
    type: string
    sql: ${TABLE}.period_name ;;
    description: "The name of the accounting period, e.g., 'JAN-23'."
    group_label: "Time"
  }

  dimension: actual_or_budget {
    label: "Actual or Budget"
    description: "Identifies if the record is an Actual ('A') or Budget ('B') amount."
    type: string
    sql:
      CASE
        WHEN ${TABLE}.actual_flag = 'A' THEN 'Actual'
        WHEN ${TABLE}.actual_flag = 'B' THEN 'Budget'
        ELSE 'Other'
      END ;;
    group_label: "Account Details"
  }

  dimension: company {
    label: "Company"
    description: "The company or legal entity segment of the account."
    type: string
    sql: ${gl_code_combinations.segment1} ;;
    group_label: "Account Details"
  }

  dimension: cost_center {
    label: "Cost Center"
    description: "The cost center or department segment of the account. Used for departmental budget tracking."
    type: string
    sql: ${gl_code_combinations.segment2} ;;
    group_label: "Account Details"
  }

  dimension: natural_account {
    label: "Natural Account"
    description: "The natural account segment, representing the type of account (e.g., 'Salaries', 'Software')."
    type: string
    sql: ${gl_code_combinations.segment3} ;;
    group_label: "Account Details"
  }

  dimension: intercompany {
    label: "Intercompany"
    description: "The intercompany segment, used for transactions between different company codes."
    type: string
    sql: ${gl_code_combinations.segment4} ;;
    group_label: "Account Details"
  }

  dimension: account_description {
    label: "Account Description"
    description: "The full description of the account combination."
    type: string
    sql: ${gl_code_combinations.description} ;;
    group_label: "Account Details"
  }

  dimension: budget_name {
    label: "Budget Name"
    description: "The name of the budget version being used."
    type: string
    sql: ${gl_budget_versions.budget_name} ;;
    group_label: "Account Details"
  }

  # --------------------------------------------------------------------------------
  # Base Measures (Hidden)
  # --------------------------------------------------------------------------------

  measure: net_movement_raw {
    type: number
    sql: ${TABLE}.period_net_dr - ${TABLE}.period_net_cr ;;
    hidden: yes
  }

  # --------------------------------------------------------------------------------
  # KPI Measures
  # --------------------------------------------------------------------------------

  measure: actual_amount {
    label: "Actual Amount"
    description: "The total actuals amount for a given account and period."
    type: sum
    sql: ${net_movement_raw} ;;
    filters: {
      field: actual_or_budget
      value: "Actual"
    }
    value_format_name: usd
    group_label: "Budget vs. Actuals KPIs"
  }

  measure: budget_amount {
    label: "Budget Amount"
    description: "The total budgeted amount for a given account and period."
    type: sum
    sql: ${net_movement_raw} ;;
    filters: {
      field: actual_or_budget
      value: "Budget"
    }
    value_format_name: usd
    group_label: "Budget vs. Actuals KPIs"
  }

  measure: budget_variance {
    label: "Budget Variance"
    description: "The difference between the Actual Amount and the Budget Amount. A positive value indicates being over budget."
    type: number
    sql: ${actual_amount} - ${budget_amount} ;;
    value_format_name: usd
    group_label: "Budget vs. Actuals KPIs"
  }

  measure: variance_percentage {
    label: "Variance %"
    description: "The budget variance expressed as a percentage of the total budget. (Actual - Budget) / Budget"
    type: number
    sql: SAFE_DIVIDE(${budget_variance}, ${budget_amount}) ;;
    value_format_name: percent_2
    group_label: "Budget vs. Actuals KPIs"
  }

  # --------------------------------------------------------------------------------
  # Other Financial Measures
  # --------------------------------------------------------------------------------

  measure: net_movement {
    label: "Net Movement"
    description: "The net change in an account's balance over a period, calculated as the difference between total debits and total credits."
    type: sum
    sql: ${net_movement_raw} ;;
    value_format_name: usd
    group_label: "Financial Position KPIs"
  }

  measure: ending_balance {
    label: "Ending Balance"
    description: "The closing balance of an account for a given period."
    type: number
    sql: SUM(${TABLE}.begin_balance_dr - ${TABLE}.begin_balance_cr + ${TABLE}.period_net_dr - ${TABLE}.period_net_cr) ;;
    value_format_name: usd
    group_label: "Financial Position KPIs"
  }
}