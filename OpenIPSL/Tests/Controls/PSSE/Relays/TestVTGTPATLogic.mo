within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestVTGTPATLogic "Unit test verifying single- and multi-stage VTGTPAT timing, reset, latching, and over/under-voltage logic"
  extends Modelica.Icons.Example;

  OpenIPSL.Types.PerUnit vDipShort "Under-voltage dip shorter than TP (0.15 s < 0.20 s)";
  OpenIPSL.Types.PerUnit vDipLatch "Under-voltage dip exceeding TP and recovering during TB";
  OpenIPSL.Types.PerUnit vOverVolt "Over-voltage surge exceeding VU = 1.25 pu";
  OpenIPSL.Types.PerUnit vDeepDip "Deep under-voltage dip for instantaneous pickup/trip tests";
  OpenIPSL.Types.PerUnit vTwoDips "Two consecutive 0.15 s dips separated by 0.15 s recovery";
  OpenIPSL.Types.PerUnit vMultiStage "Deep 1.005 s dip testing 3-stage array coordination";

  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT uvRideThrough(
    useVoltageInput=true, VL={0.70}, VU={1.20}, TP={0.20}, TB={0.05})
    "Case 1: Ride-through reset when dip < TP"
    annotation (Placement(transformation(extent={{-20,76},{0,96}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT uvTripLatched(
    useVoltageInput=true, VL={0.70}, VU={1.20}, TP={0.20}, TB={0.05})
    "Case 2: Latched trip when recovery occurs during TB"
    annotation (Placement(transformation(extent={{-20,48},{0,68}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT ovTrip(
    useVoltageInput=true, VL={0.0}, VU={1.25}, TP={0.10}, TB={0.01})
    "Case 3: Over-voltage trip (Stage 1 settings: 0.0, 1.25, 0.10, 0.01)"
    annotation (Placement(transformation(extent={{-20,20},{0,40}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT instPickup(
    useVoltageInput=true, VL={0.50}, VU={1.20}, TP={0.0}, TB={0.05})
    "Case 4: Instantaneous pickup (TP = 0, TB = 0.05 s)"
    annotation (Placement(transformation(extent={{-20,-8},{0,12}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT instTrip(
    useVoltageInput=true, VL={0.50}, VU={1.20}, TP={0.0}, TB={0.0})
    "Case 5: Instantaneous trip (TP = 0, TB = 0)"
    annotation (Placement(transformation(extent={{-20,-36},{0,-16}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT nonCumulative(
    useVoltageInput=true, VL={0.70}, VU={1.20}, TP={0.20}, TB={0.05})
    "Case 6: Non-cumulative timer reset across two 0.15 s dips"
    annotation (Placement(transformation(extent={{-20,-64},{0,-44}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT multiStage(
    useVoltageInput=true,
    VL={0.00, 0.50, 0.70},
    VU={1.25, 1.20, 1.20},
    TP={0.10, 1.00, 1.20},
    TB={0.01, 0.01, 0.01})
    "Case 7: Single 3-stage array relay coordinating pickup, reset, and latched trip"
    annotation (Placement(transformation(extent={{-20,-92},{0,-72}})));

equation
  vDipShort   = if time >= 1.0 and time < 1.15 then 0.60 else 1.0;
  vDipLatch   = if time >= 1.0 and time < 1.22 then 0.60 else 1.0;
  vOverVolt   = if time >= 1.0 and time < 1.50 then 1.30 else 1.0;
  vDeepDip    = if time >= 1.0 and time < 1.50 then 0.40 else 1.0;
  vTwoDips    = if (time >= 0.5 and time < 0.65) or (time >= 0.8 and time < 0.95) then 0.60 else 1.0;
  vMultiStage = if time >= 0.5 and time < 1.505 then 0.40 else 1.0;

  uvRideThrough.V_in = vDipShort;
  uvTripLatched.V_in = vDipLatch;
  ovTrip.V_in = vOverVolt;
  instPickup.V_in = vDeepDip;
  instTrip.V_in = vDeepDip;
  nonCumulative.V_in = vTwoDips;
  multiStage.V_in = vMultiStage;

  annotation (
    experiment(StopTime=2.0, Tolerance=1e-6),
    Documentation(info="<html>
<p>Deterministic signal-level unit test exercising seven <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a> scenarios: ride-through timer reset, breaker-delay latching after pickup timeout, over-voltage tripping, instantaneous pickup (<code>TP = 0</code>), instantaneous trip (<code>TP = TB = 0</code>), non-cumulative reset across sequential dips, and a single 3-stage array relay verifying independent stage timing and OR-ed trip output.</p>
</html>"));
end TestVTGTPATLogic;
