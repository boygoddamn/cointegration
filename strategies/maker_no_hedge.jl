using Atra.Common: Timestamp, TimeDelta, Amount, INVERSE_CALL_OPTION,
    INVERSE_PUT_OPTION
using Atra.Simulation: ExchangeState, empty_limit_orders, empty_market_orders,
    get_instrument, get_ask_book, get_bid_book, days,
    run_legacy_simulator, run_strategy_main


function make_all_instruments(ts::Timestamp, 
                              state::ExchangeState, 
                              horizon::TimeDelta, 
                              max_contracts_per_order::Amount)

    limit_orders = empty_limit_orders()

    for key_instr in keys(state)
        contract = key_instr.contract
        maturity = key_instr.maturity

        allowed_contracts = [INVERSE_CALL_OPTION, INVERSE_PUT_OPTION]
        if !(contract in allowed_contracts)
            continue
        end
        if maturity.v > ts.v + horizon.v
            continue
        end

        book_val = state.data[key_instr]
        instr = get_instrument(key_instr)

        ask_price = get_ask_book(book_val, instr).start_price
        bid_price = get_bid_book(book_val, instr).start_price

        limit_orders[(key_instr, false)] = (ask_price, max_contracts_per_order.v)
        limit_orders[(key_instr, true)] = (bid_price, max_contracts_per_order.v)
    end

    return empty_market_orders(), limit_orders
end

function no_hedging_strategy_factory(config::Dict)
    horizon_ = days(config["horizon_days"])
    max_contracts_per_order_ = Amount(config["max_contracts_per_order"])
    return sim_state_ -> make_all_instruments(sim_state_.ts, sim_state_.state, horizon_, max_contracts_per_order_)
end

if abspath(PROGRAM_FILE) == @__FILE__
    run_strategy_main(strategy_factory=no_hedging_strategy_factory)
end
