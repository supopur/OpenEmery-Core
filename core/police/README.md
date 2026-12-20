# Police and traffic

## Planned work

Patrol, pursuit, arrest, checkpoint and diversion commands should own the
state of their assignments. Removing a roadblock or cancelling a diversion
should release the affected traffic.

## Available today

The [traffic advisor](../lights/README.md) currently changes the light pattern
only. The engine handles yielding to emergency vehicles.
