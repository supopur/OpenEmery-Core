// SPDX-License-Identifier: MIT-0
// OECore profiles against the enhanced fixed-step solver, without starting an engine test suite.
#include "oe/sim/water.hpp"
#include <cassert>
#include <cmath>
#include <iostream>

using namespace oe::sim;

int main() {
    WaterWorker worker;
    PumpWork truck{{1}, 0, 2000, 30, 2000, 10, 0.05f, {}};
    WaterDemand attack{};
    attack.length = 15;
    attack.diameter = 0.042f;
    attack.nozzle = {235, 6, 0, false};
    WaterDemand wildland = attack;
    wildland.diameter = 0.025f;
    wildland.nozzle.litres_per_minute = 80;
    truck.requests = {attack, wildland};
    auto step = [&] {
        worker.submit({truck});
        truck = worker.collect().front();
        assert(truck.litres >= 0 && truck.litres <= truck.capacity);
    };
    for (int tick = 0; tick < 1200; ++tick) {
        step();
        assert(truck.litres == 0 && std::abs(truck.delivered - 30) < 0.001f);
        const auto& c = truck.requests[0];
        const auto& d = truck.requests[1];
        assert(d.pressure > 0 && d.pressure < 6 && c.delivered > d.delivered);
        assert(std::abs(c.delivered / d.delivered - 235.f / 80) < 0.001f);
    }
    truck.intake = 0;
    step();
    assert(truck.delivered == 0);
    truck.litres = 0.1f;
    step();
    assert(std::abs(truck.delivered * truck.seconds / 60 - 0.1f) < 0.0001f);
    truck.litres = truck.capacity;
    truck.requests.assign(12, attack);
    step();
    assert(std::abs(truck.delivered - truck.pump_flow) < 0.001f);
    truck.requests = {attack};
    truck.requests.front().elevation = 110;
    step();
    assert(truck.delivered == 0);
    truck.requests.clear();
    truck.intake = 2000;
    step();
    assert(truck.litres == truck.capacity);
    std::cout << "OECore water balance passed\n";
}
