within OpenIPSL.Electrical.Controls.PSSE.Relays;
model FRQTPAT "Multi-stage under/over-frequency generator trip relay (PSS/E FRQTPAT)"
  outer OpenIPSL.Electrical.SystemBase SysData
    "System base power and nominal frequency";

  parameter Boolean useFrequencyInput = false
    "= true to supply monitored frequency (Hz) via f_in instead of measuring bus frequency at PwPin p"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(tab="General"));
  parameter Modelica.Units.SI.Time Tf(min=1e-4) = 0.04
    "Bus frequency washout filter time constant when measuring at PwPin p"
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
    "Timer status per stage (PSS/E internal ICON M+5: 0 = idle, 1 = pickup, 2 = breaker, 3 = tripped)";
  Modelica.Units.SI.Time timerMemory[nStages]
    "Timer memory per stage (PSS/E VAR L: elapsed time in active timing stage)";
  Boolean stageTrip[nStages] "Individual trip output per stage";

protected
  OpenIPSL.Types.Angle phi(start=0.0)
    "Filtered bus voltage angle for wrap-free frequency estimation";
  Modelica.Units.SI.Frequency df "Measured bus frequency deviation (Hz)";
  BaseClasses.FRQTPATStage stage[nStages](
    FL=FL,
    FU=FU,
    TP=TP,
    TB=TB) "Independent under/over-frequency trip relay stages"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));

initial equation
  if not useFrequencyInput then
    phi = atan2(p.vi, p.vr);
  else
    phi = 0.0;
  end if;

equation
  if useFrequencyInput then
    der(phi) = 0.0;
    df = 0.0;
    f = f_in;
  else
    p.ir = 0.0;
    p.ii = 0.0;
    df = atan2(p.vi*cos(phi) - p.vr*sin(phi), p.vr*cos(phi) + p.vi*sin(phi))/(2*Modelica.Constants.pi*Tf);
    der(phi) = 2*Modelica.Constants.pi*df;
    f = SysData.fn + df;
  end if;

  for i in 1:nStages loop
    stage[i].f_in = f;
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
<p>Implements a single- or multi-stage Siemens PSS&reg;E <code>FRQTPAT</code> under/over-frequency generator trip relay (ANSI 81U/81O). The relay monitors the frequency <code>f</code> (in Hz) at bus <code>M</code>—either via a wrap-free rotated-phasor washout filter on zero-current electrical tap <code>p</code> (time constant <code>Tf</code>, nominal frequency <code>SysData.fn</code>) or via external signal input <code>f_in</code>—against <code>nStages = size(FL, 1)</code> independent protection stages and asserts <code>trip = true</code> as soon as any stage completes its pickup (<code>TP[k]</code>) and breaker (<code>TB[k]</code>) delays.</p>
<p>For each stage <code>k</code>, when <code>f &lt; FL[k]</code> or <code>f &gt; FU[k]</code> persists continuously for <code>TP[k]</code>, that stage latches (<code>timeoutFlag[k] = 1</code>) and waits for <code>TB[k]</code> before asserting <code>stageTrip[k] = true</code>. Frequency recovery back inside <code>[FL[k], FU[k]]</code> resets stage <code>k</code> if it occurs before <code>TP[k]</code> elapses, but does not abort tripping once latched during <code>TB[k]</code>. Internal per-stage arrays <code>delayFlag</code> (<code>M+3</code>), <code>timeoutFlag</code> (<code>M+4</code>), <code>timerStatus</code> (<code>M+5</code>), and <code>timerMemory</code> (<code>L</code>) are read-only state variables.</p>
<p>Wire <code>trip</code> directly to <a href=\"modelica://OpenIPSL.Electrical.Events.Breaker\">Breaker</a> (synchronous machines) or <a href=\"modelica://OpenIPSL.Electrical.Events.GeneratorBreaker\">GeneratorBreaker</a> (synchronous machines and current-injection inverters such as <code>REGCA1</code>/<code>BESS</code>). See also <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a>.</p>
<h4>References</h4>
<ul>
<li>Siemens PTI: &ldquo;PSS&reg;E Model Library&rdquo;, Miscellaneous Other (<code>MINS</code>) model <code>FRQTPAT</code>.</li>
</ul>
</html>"));
end FRQTPAT;
