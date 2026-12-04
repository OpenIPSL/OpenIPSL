within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestFRQTPATLogic "Unit test verifying single- and multi-stage FRQTPAT timing, reset, latching, and over/under-frequency logic"
  extends Modelica.Icons.Example;

  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60.0)
    "System base power and nominal frequency"
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));


  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT ufRideThrough(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.20}, TB={0.05})
    "Case 1: Ride-through reset when dip < TP"
    annotation (Placement(transformation(extent={{-20,76},{0,96}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT ufTripLatched(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.20}, TB={0.05})
    "Case 2: Latched trip when frequency recovers during TB"
    annotation (Placement(transformation(extent={{-20,48},{0,68}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT ofTrip(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.20}, TB={0.01})
    "Case 3: Over-frequency trip above 62.0 Hz"
    annotation (Placement(transformation(extent={{-20,20},{0,40}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT instPickup(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.0}, TB={0.05})
    "Case 4: Instantaneous pickup (TP = 0, TB = 0.05 s)"
    annotation (Placement(transformation(extent={{-20,-8},{0,12}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT instTrip(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.0}, TB={0.0})
    "Case 5: TP = TB = 0, pickup at the step at 1.0 s, zeroDelayTrip = PSSE: times out, no trip (as PSS/E)"
    annotation (Placement(transformation(extent={{-20,-36},{0,-16}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT instTripImmediate(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.0}, TB={0.0},
    zeroDelayTrip=OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.ZeroDelayTrip.Immediate)
    "Case 8: as Case 5 with zeroDelayTrip = Immediate: trip at 1.0 s"
    annotation (Placement(transformation(extent={{30,-36},{50,-16}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT instTripNextStep(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.0}, TB={0.0},
    zeroDelayTrip=OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.ZeroDelayTrip.NextStep, tStep=0.001)
    "Case 9: as Case 5 with zeroDelayTrip = NextStep, tStep = 1 ms: trip at 1.001 s"
    annotation (Placement(transformation(extent={{30,-64},{50,-44}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT nonCumulative(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.20}, TB={0.05})
    "Case 6: Non-cumulative timer reset across two 0.15 s dips"
    annotation (Placement(transformation(extent={{-20,-64},{0,-44}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT multiStage(
    useFrequencyInput=true,
    FL={58.500, 57.000, 57.000, 0.000},
    FU={60.500, 62.000, 62.000, 100.000},
    TP={300.00, 300.00, 0.20000, 0.20000},
    TB={0.01000, 0.01000, 0.01000, 0.01000})
    "Case 7: Single 4-stage FRQTPAT relay with Busno10..Busno13 settings"
    annotation (Placement(transformation(extent={{-20,-92},{0,-72}})));

  Modelica.Blocks.Sources.RealExpression fDipShort(y=if time >= 1.0 and time < 1.15 then 56.5 else 60.0) "Under-frequency dip shorter than TP (0.15 s < 0.20 s)"
    annotation (Placement(transformation(extent={{-70,76},{-40,96}})));
  Modelica.Blocks.Sources.RealExpression fDipLatch(y=if time >= 1.0 and time < 1.22 then 56.5 else 60.0) "Under-frequency dip exceeding TP and recovering during TB"
    annotation (Placement(transformation(extent={{-70,48},{-40,68}})));
  Modelica.Blocks.Sources.RealExpression fOverFreq(y=if time >= 1.0 and time < 1.50 then 62.5 else 60.0) "Over-frequency excursion exceeding FU = 62.0 Hz"
    annotation (Placement(transformation(extent={{-70,20},{-40,40}})));
  Modelica.Blocks.Sources.RealExpression fDeepDip(y=if time >= 1.0 and time < 1.50 then 56.0 else 60.0) "Deep under-frequency dip for instantaneous pickup/trip tests"
    annotation (Placement(transformation(extent={{-70,-8},{-40,12}})));
  Modelica.Blocks.Sources.RealExpression fTwoDips(y=if (time >= 0.5 and time < 0.65) or (time >= 0.8 and time < 0.95) then 56.5 else 60.0) "Two consecutive 0.15 s under-frequency dips separated by recovery"
    annotation (Placement(transformation(extent={{-70,-64},{-40,-44}})));
  Modelica.Blocks.Sources.RealExpression fMultiStage(y=if time >= 0.5 and time < 0.705 then 56.5 else 60.0) "Under-frequency dip to 56.5 Hz testing 4-stage user settings"
    annotation (Placement(transformation(extent={{-70,-92},{-40,-72}})));

equation
  connect(fDipShort.y, ufRideThrough.f_in) annotation (Line(points={{-38.5,86},{-22,86}}, color={0,0,127}));
  connect(fDipLatch.y, ufTripLatched.f_in) annotation (Line(points={{-38.5,58},{-22,58}}, color={0,0,127}));
  connect(fOverFreq.y, ofTrip.f_in) annotation (Line(points={{-38.5,30},{-22,30}}, color={0,0,127}));
  connect(fDeepDip.y, instPickup.f_in) annotation (Line(points={{-38.5,2},{-22,2}}, color={0,0,127}));
  connect(fDeepDip.y, instTrip.f_in) annotation (Line(points={{-38.5,2},{-30,2},{-30,-26},{-22,-26}}, color={0,0,127}));
  connect(fDeepDip.y, instTripImmediate.f_in) annotation (Line(points={{-38.5,2},{-30,2},{-30,-10},{20,-10},{20,-26},{28,-26}}, color={0,0,127}));
  connect(fDeepDip.y, instTripNextStep.f_in) annotation (Line(points={{-38.5,2},{-30,2},{-30,-10},{20,-10},{20,-54},{28,-54}}, color={0,0,127}));
  connect(fTwoDips.y, nonCumulative.f_in) annotation (Line(points={{-38.5,-54},{-22,-54}}, color={0,0,127}));
  connect(fMultiStage.y, multiStage.f_in) annotation (Line(points={{-38.5,-82},{-22,-82}}, color={0,0,127}));

  annotation (
    experiment(StopTime=2.0, Tolerance=1e-6),
    Documentation(info="<html>
<p>Deterministic signal-level unit test exercising nine <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT\">FRQTPAT</a> scenarios: ride-through timer reset, breaker-delay latching after pickup timeout, over-frequency tripping, instantaneous pickup (<code>TP = 0</code>), non-cumulative reset across sequential dips, a single 4-stage array relay (<code>FL = {58.5, 57.0, 57.0, 0.0}</code>, <code>FU = {60.5, 62.0, 62.0, 100.0}</code>, <code>TP = {300.0, 300.0, 0.20, 0.20}</code>, <code>TB = {0.01, 0.01, 0.01, 0.01}</code>), and the three options of <code>zeroDelayTrip</code> for a stage with <code>TP = TB = 0</code> that picks up at the frequency step at 1.0 s:</p>
<ul>
<li>Case 5, <code>PSSE</code> (the default): the stage times out (<code>timerStatus = 4</code>) and does not trip, as PSS&reg;E 36.2.1 does when a stage with <code>TP = TB = 0</code> picks up at the step at which a disturbance is applied. A step of the input frequency stands in for such a disturbance here; a frequency measured at the bus (<code>useFrequencyInput = false</code>) does not step, so with it the stage trips at the instant the frequency crosses the threshold, as in PSS&reg;E.</li>
<li>Case 8, <code>Immediate</code>: trip at 1.0 s.</li>
<li>Case 9, <code>NextStep</code> with <code>tStep = 0.001</code> s: trip at 1.001 s, PSS&reg;E's result with <code>TB</code> equal to its 1 ms time step.</li>
</ul>
</html>"));
end TestFRQTPATLogic;
