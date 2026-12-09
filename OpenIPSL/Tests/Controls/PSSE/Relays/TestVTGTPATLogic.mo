within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestVTGTPATLogic "Unit test verifying single- and multi-stage VTGTPAT timing, reset, latching, and over/under-voltage logic"
  extends Modelica.Icons.Example;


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
    "Case 5: TP = TB = 0, pickup at the step at 1.0 s, zeroDelayTrip = PSSE: times out, no trip (as PSS/E)"
    annotation (Placement(transformation(extent={{-20,-36},{0,-16}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT instTripImmediate(
    useVoltageInput=true, VL={0.50}, VU={1.20}, TP={0.0}, TB={0.0},
    zeroDelayTrip=OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.ZeroDelayTrip.Immediate)
    "Case 8: as Case 5 with zeroDelayTrip = Immediate: trip at 1.0 s"
    annotation (Placement(transformation(extent={{30,-36},{50,-16}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT instTripNextStep(
    useVoltageInput=true, VL={0.50}, VU={1.20}, TP={0.0}, TB={0.0},
    zeroDelayTrip=OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.ZeroDelayTrip.NextStep, tStep=0.001)
    "Case 9: as Case 5 with zeroDelayTrip = NextStep, tStep = 1 ms: trip at 1.001 s"
    annotation (Placement(transformation(extent={{30,-64},{50,-44}})));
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

  Modelica.Blocks.Sources.RealExpression vDipShort(y=if time >= 1.0 and time < 1.15 then 0.60 else 1.0) "Under-voltage dip shorter than TP (0.15 s < 0.20 s)"
    annotation (Placement(transformation(extent={{-70,76},{-40,96}})));
  Modelica.Blocks.Sources.RealExpression vDipLatch(y=if time >= 1.0 and time < 1.22 then 0.60 else 1.0) "Under-voltage dip exceeding TP and recovering during TB"
    annotation (Placement(transformation(extent={{-70,48},{-40,68}})));
  Modelica.Blocks.Sources.RealExpression vOverVolt(y=if time >= 1.0 and time < 1.50 then 1.30 else 1.0) "Over-voltage surge exceeding VU = 1.25 pu"
    annotation (Placement(transformation(extent={{-70,20},{-40,40}})));
  Modelica.Blocks.Sources.RealExpression vDeepDip(y=if time >= 1.0 and time < 1.50 then 0.40 else 1.0) "Deep under-voltage dip for instantaneous pickup/trip tests"
    annotation (Placement(transformation(extent={{-70,-8},{-40,12}})));
  Modelica.Blocks.Sources.RealExpression vTwoDips(y=if (time >= 0.5 and time < 0.65) or (time >= 0.8 and time < 0.95) then 0.60 else 1.0) "Two consecutive 0.15 s dips separated by 0.15 s recovery"
    annotation (Placement(transformation(extent={{-70,-64},{-40,-44}})));
  Modelica.Blocks.Sources.RealExpression vMultiStage(y=if time >= 0.5 and time < 1.505 then 0.40 else 1.0) "Deep 1.005 s dip testing 3-stage array coordination"
    annotation (Placement(transformation(extent={{-70,-92},{-40,-72}})));

equation
  connect(vDipShort.y, uvRideThrough.V_in) annotation (Line(points={{-38.5,86},{-22,86}}, color={0,0,127}));
  connect(vDipLatch.y, uvTripLatched.V_in) annotation (Line(points={{-38.5,58},{-22,58}}, color={0,0,127}));
  connect(vOverVolt.y, ovTrip.V_in) annotation (Line(points={{-38.5,30},{-22,30}}, color={0,0,127}));
  connect(vDeepDip.y, instPickup.V_in) annotation (Line(points={{-38.5,2},{-22,2}}, color={0,0,127}));
  connect(vDeepDip.y, instTrip.V_in) annotation (Line(points={{-38.5,2},{-30,2},{-30,-26},{-22,-26}}, color={0,0,127}));
  connect(vDeepDip.y, instTripImmediate.V_in) annotation (Line(points={{-38.5,2},{-30,2},{-30,-10},{20,-10},{20,-26},{28,-26}}, color={0,0,127}));
  connect(vDeepDip.y, instTripNextStep.V_in) annotation (Line(points={{-38.5,2},{-30,2},{-30,-10},{20,-10},{20,-54},{28,-54}}, color={0,0,127}));
  connect(vTwoDips.y, nonCumulative.V_in) annotation (Line(points={{-38.5,-54},{-22,-54}}, color={0,0,127}));
  connect(vMultiStage.y, multiStage.V_in) annotation (Line(points={{-38.5,-82},{-22,-82}}, color={0,0,127}));

  annotation (
    experiment(StopTime=2.0, Tolerance=1e-6),
    Documentation(info="<html>
<p>Deterministic signal-level unit test exercising nine <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a> scenarios: ride-through timer reset, breaker-delay latching after pickup timeout, over-voltage tripping, instantaneous pickup (<code>TP = 0</code>), non-cumulative reset across sequential dips, a single 3-stage array relay verifying independent stage timing and OR-ed trip output, and the three options of <code>zeroDelayTrip</code> for a stage with <code>TP = TB = 0</code> that picks up at the voltage step at 1.0 s:</p>
<ul>
<li>Case 5, <code>PSSE</code> (the default): the stage times out (<code>timerStatus = 4</code>) and does not trip, as PSS&reg;E 36.2.1 does when a stage with <code>TP = TB = 0</code> picks up at the step at which a disturbance is applied.</li>
<li>Case 8, <code>Immediate</code>: trip at 1.0 s.</li>
<li>Case 9, <code>NextStep</code> with <code>tStep = 0.001</code> s: trip at 1.001 s, PSS&reg;E's result with <code>TB</code> equal to its 1 ms time step.</li>
</ul>
</html>"));
end TestVTGTPATLogic;
