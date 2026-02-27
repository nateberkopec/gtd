require 'test_helper'
require 'date'
require_relative '../../../../lib/gtd/ynab/api_client'

class GTD::YNAB::ApiClientTest < Minitest::Test
  def test_fetch_unapproved_transactions_maps_fields
    api = fake_api(
      accounts: [Struct.new(:id, :name).new('acct-1', 'C1 Venture')],
      payees: [Struct.new(:id, :name).new('payee-1', 'Queen Sheba')],
      categories: [Struct.new(:id, :name).new('cat-1', 'Fun')],
      transactions: [
        Struct.new(
          :id,
          :date,
          :payee_id,
          :import_payee_name,
          :amount,
          :account_id,
          :category_id,
          :approved
        ).new('txn-1', Date.new(2026, 2, 20), 'payee-1', nil, -58_350, 'acct-1', 'cat-1', false)
      ]
    )

    transactions = GTD::YNAB::ApiClient.new(api: api).fetch_unapproved_transactions

    assert_equal 1, transactions.length
    assert_equal 'txn-1', transactions[0]['id']
    assert_equal 'Queen Sheba', transactions[0]['payee_name']
    assert_equal 'C1 Venture', transactions[0]['account_name']
    assert_equal 'Fun', transactions[0]['ynab_category']
  end

  def test_submit_updates_returns_without_api_call_when_empty
    api = fake_api
    calls = 0
    api.transactions.define_singleton_method(:update_transactions) { |_budget_id, _payload| calls += 1 }

    GTD::YNAB::ApiClient.new(api: api).submit_updates([])

    assert_equal 0, calls
  end

  def test_find_category_by_name_supports_exact_and_partial_match
    api = fake_api(categories: [Struct.new(:id, :name).new('cat-1', 'Fun Money')])
    client = GTD::YNAB::ApiClient.new(api: api)

    assert_equal 'cat-1', client.find_category_by_name('Fun Money')['id']
    assert_equal 'cat-1', client.find_category_by_name('fun')['id']
  end

  private

  def fake_api(accounts: [], payees: [], categories: [], transactions: [])
    api = Object.new

    accounts_api = Object.new
    accounts_api.define_singleton_method(:get_accounts) do |_budget_id|
      data = Struct.new(:accounts).new(accounts)
      Struct.new(:data).new(data)
    end

    payees_api = Object.new
    payees_api.define_singleton_method(:get_payees) do |_budget_id|
      data = Struct.new(:payees).new(payees)
      Struct.new(:data).new(data)
    end

    categories_api = Object.new
    categories_api.define_singleton_method(:get_categories) do |_budget_id|
      group = Struct.new(:categories).new(categories)
      data = Struct.new(:category_groups).new([group])
      Struct.new(:data).new(data)
    end

    transactions_api = Object.new
    transactions_api.define_singleton_method(:get_transactions) do |_budget_id, _opts|
      data = Struct.new(:transactions).new(transactions)
      Struct.new(:data).new(data)
    end

    api.define_singleton_method(:accounts) { accounts_api }
    api.define_singleton_method(:payees) { payees_api }
    api.define_singleton_method(:categories) { categories_api }
    api.define_singleton_method(:transactions) { transactions_api }
    api
  end
end
