within OpenIPSL.Electrical.Controls.PSSE.Relays;
model VTGTPAT "Multi-stage under/over-voltage generator trip relay (PSS/E VTGTPAT)"
  parameter Boolean useVoltageInput = false
    "= true to supply monitored per-unit voltage via V_in instead of PwPin p"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(tab="General"));
  parameter OpenIPSL.Types.PerUnit VL[:] = {0.0}
    "Lower voltage thresholds per stage (PSS/E CON J)"
    annotation (Dialog(group="Relay Settings"));
  parameter Integer nStages(min=1) = size(VL, 1)
    "Number of under/over-voltage trip stages"
    annotation (Evaluate=true, Dialog(group="Relay Settings", enable=false));
  parameter OpenIPSL.Types.PerUnit VU[nStages] = fill(999.0, nStages)
    "Upper voltage thresholds per stage (PSS/E CON J+1)"
    annotation (Dialog(group="Relay Settings"));
  parameter Modelica.Units.SI.Time TP[nStages](each min=0.0) = zeros(nStages)
    "Relay pickup times per stage (PSS/E CON J+2)"
    annotation (Dialog(group="Relay Settings"));
  parameter Modelica.Units.SI.Time TB[nStages](each min=0.0) = fill(0.05, nStages)
    "Breaker opening times per stage (PSS/E CON J+3)"
    annotation (Dialog(group="Relay Settings"));
  parameter BaseClasses.ZeroDelayTrip zeroDelayTrip = BaseClasses.ZeroDelayTrip.PSSE
    "What a stage with TP = TB = 0 does when it picks up: as PSS/E, at once, or tStep later"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Stages with TP = TB = 0"));
  parameter Modelica.Units.SI.Time tStep(min=0.0) = 0.001
    "Trip delay of a stage with TP = TB = 0 when zeroDelayTrip = NextStep (PSS/E: the time step DELT)"
    annotation (Dialog(tab="Advanced", group="Stages with TP = TB = 0",
      enable=zeroDelayTrip == BaseClasses.ZeroDelayTrip.NextStep));
  parameter OpenIPSL.Types.PerUnit dVStep(min=0.0) = 0.005
    "Margin inside the bounds V must have had just before a pickup for the pickup to count as an event step when zeroDelayTrip = PSSE"
    annotation (Dialog(tab="Advanced", group="Stages with TP = TB = 0",
      enable=zeroDelayTrip == BaseClasses.ZeroDelayTrip.PSSE));
  parameter Integer monitoredBus = 0
    "Bus number where voltage is monitored (PSS/E ICON M)"
    annotation (Dialog(group="PSS/E Metadata"));
  parameter Integer generatorBus = 0
    "Generator bus number where relay is located (PSS/E ICON M+1)"
    annotation (Dialog(group="PSS/E Metadata"));
  parameter String generatorId = "1"
    "Generator ID disconnected by relay (PSS/E ICON M+2)"
    annotation (Dialog(group="PSS/E Metadata"));

  OpenIPSL.Interfaces.PwPin p if not useVoltageInput
    "Monitored bus electrical terminal (zero current draw)"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}}),
        iconTransformation(extent={{-110,-10},{-90,10}})));
  Modelica.Blocks.Interfaces.RealInput V_in if useVoltageInput
    "External monitored bus voltage magnitude (pu)"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.BooleanOutput trip
    "Combined generator trip command (true when any stage trips)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}}),
        iconTransformation(extent={{100,-10},{120,10}})));

  OpenIPSL.Types.PerUnit V "Monitored bus voltage magnitude (pu)";
  Boolean outOfBounds[nStages] "True for stage k when V violates VL[k] or VU[k]";
  Integer delayFlag[nStages]
    "Delay flags per stage (PSS/E internal ICON M+3: 0 = idle, 1 = delay active)";
  Integer timeoutFlag[nStages]
    "Timeout flags per stage (PSS/E internal ICON M+4: 0 = not timed out, 1 = latched)";
  Integer timerStatus[nStages]
    "Timer status per stage (PSS/E internal ICON M+5: 0 = idle, 1 = pickup, 2 = breaker, 3 = tripped, 4 = timed out at an event step and not tripped, as PSS/E)";
  Modelica.Units.SI.Time timerMemory[nStages]
    "Timer memory per stage (PSS/E VAR L): the time the running timer expires, 9999 when idle, the trip time after a trip";
  Boolean stageTrip[nStages] "Individual trip output per stage";

protected
  BaseClasses.VTGTPATStage stage[nStages](
    VL=VL,
    VU=VU,
    TP=TP,
    TB=TB,
    each zeroDelayTrip=zeroDelayTrip,
    each tStep=tStep,
    each duStep=dVStep) "Independent under/over-voltage trip relay stages"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));

  Modelica.Blocks.Interfaces.RealInput VInt "Monitored voltage, from V_in or measured at p";
  BaseClasses.VoltageMagnitude meas if not useVoltageInput "Voltage magnitude at p";
  final parameter Boolean detectStep = zeroDelayTrip == BaseClasses.ZeroDelayTrip.PSSE and min(TP + TB) <= 0.0
    "= true when a stage needs to know whether it picks up at an event step"
    annotation (Evaluate=true);
  BaseClasses.StepDetector stepDetector if detectStep "Measures a step of V at an event";
  Modelica.Blocks.Interfaces.RealInput uPre "V just before an event, from the fast tracker";

equation
  connect(V_in, VInt);
  connect(p, meas.p);
  connect(meas.V, VInt);
  V = VInt;
  connect(VInt, stepDetector.u);
  connect(stepDetector.y, uPre);
  if not detectStep then
    uPre = 0.0 "No stage with TP = TB = 0 and zeroDelayTrip = PSSE: no tracker, value unused";
  end if;

  for i in 1:nStages loop
    stage[i].V_in = V;
    stage[i].uPre = uPre;
    outOfBounds[i] = stage[i].outOfBounds;
    delayFlag[i] = stage[i].delayFlag;
    timeoutFlag[i] = stage[i].timeoutFlag;
    timerStatus[i] = stage[i].timerStatus;
    timerMemory[i] = stage[i].timerMemory;
    stageTrip[i] = stage[i].trip;
  end for;

  trip = Modelica.Math.BooleanVectors.anyTrue(stageTrip);

  annotation (
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}), graphics={
      Rectangle(
        extent={{-100,100},{100,-100}},
        lineColor={28,108,200},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
      Text(
        extent={{-90,65},{90,15}},
        textColor={28,108,200},
        textStyle={TextStyle.Bold},
        textString="27/59"),
      Text(
        extent={{-90,-10},{90,-55}},
        textColor={0,0,255},
        textString="VTGTPAT"),
      Text(
        extent={{-150,150},{150,110}},
        textColor={64,64,64},
        textString="%name")}),
    Documentation(info="<html>
<p>Implements a single- or multi-stage Siemens PSS&reg;E <code>VTGTPAT</code> under/over-voltage generator trip relay. The relay monitors the per-unit voltage magnitude <code>V</code> at bus <code>M</code> (via zero-current electrical tap <code>p</code> or signal input <code>V_in</code>) against <code>nStages = size(VL, 1)</code> independent protection stages and asserts <code>trip = true</code> as soon as any stage completes its pickup (<code>TP[k]</code>) and breaker (<code>TB[k]</code>) delays.</p>
<p>For each stage <code>k</code>, when <code>V &lt; VL[k]</code> or <code>V &gt; VU[k]</code> persists continuously for <code>TP[k]</code>, that stage latches (<code>timeoutFlag[k] = 1</code>) and waits for <code>TB[k]</code> before asserting <code>stageTrip[k] = true</code>. Voltage recovery back inside <code>[VL[k], VU[k]]</code> resets stage <code>k</code> if it occurs before <code>TP[k]</code> elapses, but does not abort tripping once latched during <code>TB[k]</code>. Internal per-stage arrays <code>delayFlag</code> (<code>M+3</code>), <code>timeoutFlag</code> (<code>M+4</code>), <code>timerStatus</code> (<code>M+5</code>), and <code>timerMemory</code> (<code>L</code>) are read-only state variables.</p>
<h4>Stages with TP = TB = 0</h4>
<p>A stage with <code>TP[k] = 0</code> and <code>TB[k] = 0</code> trips the instant it picks up, with one exception in PSS&reg;E 36.2.1: when it picks up at the time step at which a disturbance is applied (a fault applied or cleared, a switching), PSS&reg;E reports that the breaker timer timed out but does not trip the generator, and the stage stays timed out for the rest of the simulation; a later violation does not trip it either. A stage that picks up between disturbances, as the voltage drifts across a threshold, trips at once. The parameter <code>zeroDelayTrip</code> (<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.ZeroDelayTrip\">ZeroDelayTrip</a>, tab Advanced) chooses between the two behaviours, and a third:</p>
<ul>
<li><code>PSSE</code> (default): as PSS&reg;E. A pickup at which <code>V</code> was still inside the stage's bounds by more than <code>dVStep</code> just before (read from a fast tracker, <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.StepDetector\">StepDetector</a>), so that <code>V</code> stepped across a threshold at an event, stands for a pickup at a disturbance: the stage goes to <code>timerStatus[k] = 4</code> (timed out, not tripped) and stays there. Any other pickup trips at once.</li>
<li><code>Immediate</code>: the stage trips the instant it picks up, at a disturbance or not.</li>
<li><code>NextStep</code>: the stage trips <code>tStep</code> after it picks up, the result PSS&reg;E gives with <code>TB</code> equal to its time step (<code>tStep = 0.001</code> s for a 1 ms step).</li>
</ul>
<p>Stages with <code>TP[k] &gt; 0</code> or <code>TB[k] &gt; 0</code> are the same with all three options. The step detector is included only when <code>zeroDelayTrip = PSSE</code> and a stage has <code>TP = TB = 0</code>.</p>
<p>Wire <code>trip</code> directly to <a href=\"modelica://OpenIPSL.Electrical.Events.Breaker\">Breaker</a> (synchronous machines) or <a href=\"modelica://OpenIPSL.Electrical.Events.GeneratorBreaker\">GeneratorBreaker</a> (synchronous machines and current-injection inverters such as <code>REGCA1</code>/<code>BESS</code>).</p>
<h4>References</h4>
<ul>
<li>Siemens PTI: &ldquo;PSS&reg;E Model Library&rdquo;, Miscellaneous Other (<code>MINS</code>) model <code>VTGTPAT</code>.</li>
</ul>
</html>"));
end VTGTPAT;
