within OpenIPSL.Electrical.Controls.PSSE.Relays;
model FRQTPAT "Multi-stage under/over-frequency generator trip relay (PSS/E FRQTPAT)"
  outer OpenIPSL.Electrical.SystemBase SysData
    "System base power and nominal frequency";

  parameter Boolean useFrequencyInput = false
    "= true to supply monitored frequency (Hz) via f_in instead of measuring bus frequency at PwPin p"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(tab="General"));
  parameter Modelica.Units.SI.Time Tf(min=1e-4) = 0.04
    "Bus frequency filter time constant when measuring at PwPin p (PSS/E default 0.04 s)"
    annotation (Dialog(tab="General", enable=not useFrequencyInput));
  parameter Modelica.Units.SI.Frequency FL[:] = {0.0}
    "Lower frequency thresholds per stage (PSS/E CON J)"
    annotation (Dialog(group="Relay Settings"));
  parameter Integer nStages(min=1) = size(FL, 1)
    "Number of under/over-frequency trip stages"
    annotation (Evaluate=true, Dialog(group="Relay Settings", enable=false));
  parameter Modelica.Units.SI.Frequency FU[nStages] = fill(100.0, nStages)
    "Upper frequency thresholds per stage (PSS/E CON J+1)"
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
  parameter Modelica.Units.SI.Frequency dfStep(min=0.0) = 0.005
    "Margin inside the bounds f must have had just before a pickup for the pickup to count as an event step when zeroDelayTrip = PSSE"
    annotation (Dialog(tab="Advanced", group="Stages with TP = TB = 0",
      enable=zeroDelayTrip == BaseClasses.ZeroDelayTrip.PSSE));
  parameter Integer monitoredBus = 0
    "Bus number where frequency is monitored (PSS/E ICON M)"
    annotation (Dialog(group="PSS/E Metadata"));
  parameter Integer generatorBus = 0
    "Generator bus number where relay is located (PSS/E ICON M+1)"
    annotation (Dialog(group="PSS/E Metadata"));
  parameter String generatorId = "1"
    "Generator ID disconnected by relay (PSS/E ICON M+2)"
    annotation (Dialog(group="PSS/E Metadata"));

  OpenIPSL.Interfaces.PwPin p if not useFrequencyInput
    "Monitored bus electrical terminal (zero current draw)"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}}),
        iconTransformation(extent={{-110,-10},{-90,10}})));
  Modelica.Blocks.Interfaces.RealInput f_in(unit="Hz") if useFrequencyInput
    "External monitored bus frequency (Hz)"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.BooleanOutput trip
    "Combined generator trip command (true when any stage trips)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}}),
        iconTransformation(extent={{100,-10},{120,10}})));

  Modelica.Units.SI.Frequency f "Monitored bus frequency (Hz)";
  Boolean outOfBounds[nStages] "True for stage k when f violates FL[k] or FU[k]";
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
  Modelica.Blocks.Interfaces.RealInput fInt(unit="Hz") "Monitored frequency, from f_in or measured at p";
  BaseClasses.BusFrequency meas(Tf=Tf) if not useFrequencyInput "Bus frequency at p";
  BaseClasses.FRQTPATStage stage[nStages](
    FL=FL,
    FU=FU,
    TP=TP,
    TB=TB,
    each zeroDelayTrip=zeroDelayTrip,
    each tStep=tStep,
    each duStep=dfStep) "Independent under/over-frequency trip relay stages"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  final parameter Boolean detectStep = zeroDelayTrip == BaseClasses.ZeroDelayTrip.PSSE and min(TP + TB) <= 0.0
    "= true when a stage needs to know whether it picks up at an event step"
    annotation (Evaluate=true);
  BaseClasses.StepDetector stepDetector if detectStep "Measures a step of f at an event";
  Modelica.Blocks.Interfaces.RealInput uPre(unit="Hz") "f just before an event, from the fast tracker";

equation
  connect(f_in, fInt);
  connect(p, meas.p);
  connect(meas.f, fInt);
  f = fInt;
  connect(fInt, stepDetector.u);
  connect(stepDetector.y, uPre);
  if not detectStep then
    uPre = 0.0 "No stage with TP = TB = 0 and zeroDelayTrip = PSSE: no tracker, value unused";
  end if;

  for i in 1:nStages loop
    stage[i].f_in = f;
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
        textString="81U/81O"),
      Text(
        extent={{-90,-10},{90,-55}},
        textColor={0,0,255},
        textString="FRQTPAT"),
      Text(
        extent={{-150,150},{150,110}},
        textColor={64,64,64},
        textString="%name")}),
    Documentation(info="<html>
<p>Implements a single- or multi-stage Siemens PSS&reg;E <code>FRQTPAT</code> under/over-frequency generator trip relay (ANSI 81U/81O). The relay monitors the frequency <code>f</code> (in Hz) at bus <code>M</code>—either measured at the zero-current electrical tap <code>p</code> as PSS&reg;E computes its bus frequency, the derivative of the bus voltage angle through a first-order lag of time constant <code>Tf</code> with the angle steps at events left out (<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.BusFrequency\">BusFrequency</a>), or via external signal input <code>f_in</code>—against <code>nStages = size(FL, 1)</code> independent protection stages and asserts <code>trip = true</code> as soon as any stage completes its pickup (<code>TP[k]</code>) and breaker (<code>TB[k]</code>) delays.</p>
<p>For each stage <code>k</code>, when <code>f &lt; FL[k]</code> or <code>f &gt; FU[k]</code> persists continuously for <code>TP[k]</code>, that stage latches (<code>timeoutFlag[k] = 1</code>) and waits for <code>TB[k]</code> before asserting <code>stageTrip[k] = true</code>. Frequency recovery back inside <code>[FL[k], FU[k]]</code> resets stage <code>k</code> if it occurs before <code>TP[k]</code> elapses, but does not abort tripping once latched during <code>TB[k]</code>. Internal per-stage arrays <code>delayFlag</code> (<code>M+3</code>), <code>timeoutFlag</code> (<code>M+4</code>), <code>timerStatus</code> (<code>M+5</code>), and <code>timerMemory</code> (<code>L</code>) are read-only state variables.</p>
<h4>Stages with TP = TB = 0</h4>
<p>A stage with <code>TP[k] = 0</code> and <code>TB[k] = 0</code> trips the instant it picks up, with one exception in PSS&reg;E 36.2.1: when it picks up at the time step at which a disturbance is applied, PSS&reg;E reports that the breaker timer timed out but does not trip the generator, and the stage stays timed out for the rest of the simulation. PSS&reg;E's bus frequency does not step at a disturbance, and neither does the frequency measured at <code>p</code> (<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.BusFrequency\">BusFrequency</a>), so with it the exception does not arise: the stage trips the instant the frequency crosses a threshold, as in PSS&reg;E. It arises with a frequency supplied at <code>f_in</code> that steps. The parameter <code>zeroDelayTrip</code> (<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.ZeroDelayTrip\">ZeroDelayTrip</a>, tab Advanced) chooses:</p>
<ul>
<li><code>PSSE</code> (default): as PSS&reg;E. A pickup at which <code>f</code> was still inside the stage's bounds by more than <code>dfStep</code> just before (read from a fast tracker, <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.StepDetector\">StepDetector</a>), so that <code>f</code> stepped across a threshold at an event, stands for a pickup at a disturbance: the stage goes to <code>timerStatus[k] = 4</code> (timed out, not tripped) and stays there. Any other pickup trips at once.</li>
<li><code>Immediate</code>: the stage trips the instant it picks up.</li>
<li><code>NextStep</code>: the stage trips <code>tStep</code> after it picks up, the result PSS&reg;E gives with <code>TB</code> equal to its time step (<code>tStep = 0.001</code> s for a 1 ms step).</li>
</ul>
<p>Stages with <code>TP[k] &gt; 0</code> or <code>TB[k] &gt; 0</code> are the same with all three options. The step detector is included only when <code>zeroDelayTrip = PSSE</code> and a stage has <code>TP = TB = 0</code>.</p>
<p>Wire <code>trip</code> directly to <a href=\"modelica://OpenIPSL.Electrical.Events.Breaker\">Breaker</a> (synchronous machines) or <a href=\"modelica://OpenIPSL.Electrical.Events.GeneratorBreaker\">GeneratorBreaker</a> (synchronous machines and current-injection inverters such as <code>REGCA1</code>/<code>BESS</code>). See also <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a>.</p>
<h4>References</h4>
<ul>
<li>Siemens PTI: &ldquo;PSS&reg;E Model Library&rdquo;, Miscellaneous Other (<code>MINS</code>) model <code>FRQTPAT</code>.</li>
</ul>
</html>"));
end FRQTPAT;
