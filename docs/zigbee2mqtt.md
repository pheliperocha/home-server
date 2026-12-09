# Zigbee2MQTT

Release `zigbee2mqtt` (namespace `zigbee2mqtt`) runs Zigbee2MQTT and the Mosquitto broker it
publishes to. Home Assistant reads the devices through its MQTT integration.

## Hardware

- Coordinator: eWeLink **ZB-GW03** on Ethernet, `10.0.0.248` (give it a fixed DHCP lease).
  - ESP32 runs Tasmota `zbbrdgpro` (16.x) as a serial-to-TCP bridge: template pins
    GPIO2 = TCP Tx, GPIO4 = TCP Rx, `TCPBaudrate 115200`, `Rule1 on system#boot do TCPStart 8888 endon`.
  - Radio (EFR32MG21, SM-011) runs EmberZNet **7.4.5.0** (signed image from
    [xsp1989/zigbeeFirmware](https://github.com/xsp1989/zigbeeFirmware/tree/master/firmware/ZigbeeBridge_SM-011-signed/EZSP)),
    so the `ember` adapter accepts it (EZSP 13).
- Devices: Fortezza FZE01BK door lock, through the external converter in
  `kube/zigbee2mqtt/files/fortezza_fze01bk.mjs`.

Only one Zigbee2MQTT may talk to the radio at a time. Stop any other instance first.

## Secret

The chart reads `zigbee2mqtt-secrets`, created by hand (never committed):

```sh
kubectl create namespace zigbee2mqtt
kubectl -n zigbee2mqtt create secret generic zigbee2mqtt-secrets \
  --from-literal=MQTT_ZIGBEE2MQTT_PASSWORD="$(openssl rand -hex 24)" \
  --from-literal=MQTT_HOMEASSISTANT_PASSWORD="$(openssl rand -hex 24)" \
  --from-literal=FRONTEND_AUTH_TOKEN="$(openssl rand -hex 24)" \
  --from-literal=NETWORK_KEY='[..16 numbers..]' \
  --from-literal=PAN_ID='<number>' \
  --from-literal=EXT_PAN_ID='[..8 numbers..]'
```

`NETWORK_KEY`, `PAN_ID` and `EXT_PAN_ID` are the network the radio already runs. Copy them from
the `advanced` section of the current `configuration.yaml`. With other values Zigbee2MQTT forms a
new network and every device has to pair again.

## Moving an existing install in

1. Create the secret above.
2. Stop the old instance (`docker compose stop zigbee2mqtt`).
3. `helmfile -l name=zigbee2mqtt apply`, then scale the deployment to 0.
4. Copy `database.db`, `coordinator_backup.json` and `state.json` from the old `data/` into the
   `zigbee2mqtt-pv-claim` volume (for example with a temporary pod mounting the claim and
   `kubectl cp`).
5. Scale back to 1. The log should say the network was resumed, not formed, and list the lock.

## Home Assistant

Settings → Devices & services → Add integration → MQTT:
broker `mosquitto-service.zigbee2mqtt.svc.cluster.local`, port `1883`, user `homeassistant`,
password `MQTT_HOMEASSISTANT_PASSWORD`. Zigbee2MQTT publishes discovery, so the lock appears as a
`lock` entity with battery and access events.

## Access

The frontend is at `https://zigbee2mqtt.home.pheliperocha.com`, local ingress only and behind
`FRONTEND_AUTH_TOKEN`. It can unlock the door, so it gets no Cloudflare tunnel.
