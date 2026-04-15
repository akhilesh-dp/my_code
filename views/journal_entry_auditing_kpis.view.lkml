view: journal_entry_auditing_kpis {
  # Business Domain: Journal Entry Auditing
  # Generated from Business Requirements Document
  sql_table_name: `dataplatr-sandbox.oracle_gl.gl_je_lines` ;;

  join: gl_je_headers {
    type: left_outer
    sql_on: ${journal_entry_auditing_kpis.je_header_id} = ${gl_je_headers.je_header_id} ;;
    relationship: many_to_one
  }

  join: gl_je_batches {
    type: left_outer
    sql_on: ${gl_je_headers.je_batch_id} = ${gl_je_batches.je_batch_id} ;;
    relationship: many_to_one
  }

  ################################################################################################
  # KEY DIMENSIONS & PRIMARY KEY
  # Business-friendly dimensions for filtering and grouping.
  ################################################################################################

  dimension: journal_line_pk {
    primary_key: yes
    hidden: yes
    sql: ${TABLE}._fivetran_id ;;
  }

  dimension: je_header_id {
    type: number
    label: "Journal Header ID"
    description: "The unique identifier for the journal entry header."
    sql: ${TABLE}.je_header_id ;;
  }

  dimension: line_description {
    type: string
    label: "Line Description"
    description: "The detailed description provided for the individual journal line."
    sql: ${TABLE}.description ;;
  }

  dimension: journal_category {
    type: string
    label: "Journal Category"
    description: "The category assigned to the journal entry, such as 'Accrual', 'Manual', or 'Purchase Invoices'."
    sql: ${gl_je_headers.je_category} ;;
  }

  dimension: journal_source {
    type: string
    label: "Journal Source"
    description: "The originating sub-ledger or system for the journal entry, such as 'Payables' or 'Receivables'."
    sql: ${gl_je_headers.je_source} ;;
  }

  dimension: fiscal_period {
    type: string
    label: "Fiscal Period"
    description: "The accounting period name in which the journal entry is recorded (e.g., 'JAN-23')."
    sql: ${gl_je_headers.period_name} ;;
  }

  dimension: journal_batch_name {
    type: string
    label: "Journal Batch Name"
    description: "The name of the batch that contains this journal entry."
    sql: ${gl_je_batches.name} ;;
  }

  dimension: journal_header_name {
    type: string
    label: "Journal Header Name"
    description: "The name of the journal entry header."
    sql: ${gl_je_headers.name} ;;
  }

  dimension_group: effective {
    type: time
    label: "Effective Date"
    description: "The date the journal line becomes effective in the General Ledger."
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.effective_date ;;
  }

  ################################################################################################
  # MEASURES & KPIS
  # Core business metrics for auditing and financial analysis.
  ################################################################################################

  measure: number_of_journal_lines {
    type: count
    label: "Number of Journal Lines"
    description: "The total count of individual journal entry lines."
  }

  measure: total_debit {
    type: sum
    label: "Total Debit"
    description: "The sum of all debit amounts in the accounted currency."
    sql: ${TABLE}.accounted_dr ;;
    value_format_name: usd
  }

  measure: total_credit {
    type: sum
    label: "Total Credit"
    description: "The sum of all credit amounts in the accounted currency."
    sql: ${TABLE}.accounted_cr ;;
    value_format_name: usd
  }

  measure: net_amount {
    type: number
    label: "Net Amount"
    description: "The net financial impact (Total Debit - Total Credit). Should be zero for a balanced entry."
    sql: ${total_debit} - ${total_credit} ;;
    value_format_name: usd
  }

  measure: average_debit_amount {
    type: average
    label: "Average Debit Amount"
    description: "The average debit amount per journal line."
    sql: ${TABLE}.accounted_dr ;;
    value_format_name: usd
  }

  measure: average_credit_amount {
    type: average
    label: "Average Credit Amount"
    description: "The average credit amount per journal line."
    sql: ${TABLE}.accounted_cr ;;
    value_format_name: usd
  }
}