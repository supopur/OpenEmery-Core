# Water and attack lines

## Using the HLF

1. Park, place the training car and unload the two crew members.
2. Select the driver, choose **Operate pump** and target the engine. The driver
   walks to the pump marker and uses its facing. Sending the driver elsewhere,
   injury, death or recall ends the operation. A replacement must take over.
3. With the other firefighter choose **Connect C attack hose** or **Connect D
   wildland hose** on the engine. Empty hands trigger compartment pickup. A
   firefighter holding a loose hose goes directly to a compatible outlet. Each
   connection reserves one port and uses one item from the shared hose stock.
4. Ignite the car. An idle firefighter can acquire a visible fire automatically.
   Use **Extinguish** to attack a burning object or **Cool** to protect an
   exposure. Replacing the order ends the task. Movement may keep the stream
   active while it remains safe and in range.
5. **Nozzle settings** offers automatic adjustment, jet, 30-degree spray and
   90-degree fog. A manual setting trades reach for coverage. Try changing
   pressure from 6 to 2 bar. The firefighter holds position when possible and
   tries a closer safe position if the stream falls short. The engine considers
   sight, heat, smoke and remaining reach. If the crew cannot safely attack,
   they can withdraw within the length of the hose.
6. **Water and valves** shows the tank level, total discharge and each part's
   state, flow and pressure. Clicking a valve isolates its line. Reopen it and
   give a new order to resume manual cooling. Closing the valve leaves the
   coupling occupied.
7. **Disconnect hose** returns to the fitting and retains the loose hose.
   **Return equipment** also stows it. **Recall crew** brings everyone aboard.
   **Return to station** refills the tank on successful arrival. A coupled
   engine or one with an active pump cannot drive away.

## Authoring

Use a native prototype. Give each water connection a unique part name and
set its hose size and direction under **Water connectors**. Rotate and place
the separate operator marker in the position marker editor. The name goes in
`pump_marker`. The fleet's first seat uses `pump_operator`. An inventory
marker with `firehose` supplies the attack crew.

In [the playground configuration](../../tests/playground/oetables.toml) set
`water_litres`, `foam_litres`, `pump_litres_per_minute` and `pump_bar` in the
vehicle row. Each attack hose row has an ID, length in `metres`, rated
`litres_per_minute`, RGB `color` and `coupling_seconds`. The example HLF
seeds two C outlets, one D outlet and one reversible B connection. Editing
these parts changes the available connections on the next launch.

The HLF profile uses [Magirus HLF 20](https://www.magirusgroup.com/de/fileadmin/resources/Datenblaetter/Datenblatt_HLF20_Strasse.pdf)
tank and pump ratings. The [Bavarian fire school hose guide](https://feuerwehr-lernbar.bayern/fileadmin/downloads/Merkblaetter_und_Broschueren/Fahrzeug-_und_Geraetekunde/Feuerloeschschlaeuche_Version-16.0/Feuerloeschschlaeuche_Version-16.0.pdf)
informs the 15 m C42 and D25 sections. The C and D profiles use nominal rates
of 235 and 80 L/min at 6 bar from the [Rosenbauer nozzle guide](https://pim.rosenbauer.com/sharepoint-documents/2790002/de/user_manual_rte_fx_multilingual.pdf#page=24)
and [D nozzle guide](https://www.feuerwehrwertingen.de/app/download/5799224475/BedienungsanleitungHS7.pdf).
Throw, spray coverage and pressure losses are gameplay estimates. Length can
be changed per hose row.

## Scope

This batch draws from the vehicle tank. The B port is reserved for supply and
distribution. The 120 L concentrate capacity is recorded for later use.
External feeds, working hydrants, utility-worker repairs, standpipe flow,
portable pump hydraulics, joined sections, distributors, injectors and foam
discharge still need their own gameplay work. Existing equipment scripts for
those items do not deliver water through the new system.
