within OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses;
block FRQTPATStage "Single-stage under/over-frequency trip logic for PSS/E FRQTPAT"
  parameter Modelica.Units.SI.Frequency FL = 0.0
    "Lower frequency threshold (PSS/E CON J)";
  parameter Modelica.Units.SI.Frequency FU = 100.0
    "Upper frequency threshold (PSS/E CON J+1)";
  parameter Modelica.Units.SI.Time TP(min=0.0) = 0.0
    "Relay pickup time (PSS/E CON J+2)";
  parameter Modelica.Units.SI.Time TB(min=0.0) = 0.05
    "Breaker opening time (PSS/E CON J+3)";
  parameter ZeroDelayTrip zeroDelayTrip = ZeroDelayTrip.PSSE
    "What the stage does when TP = TB = 0 and it picks up";
  parameter Modelica.Units.SI.Time tStep(min=0.0) = 0.001
    "Trip delay with TP = TB = 0 and zeroDelayTrip = NextStep (PSS/E: the time step DELT)";
  final parameter Modelica.Units.SI.Time TBe = if TP <= 0.0 and TB <= 0.0 and zeroDelayTrip == ZeroDelayTrip.NextStep then tStep else TB
    "Breaker time used: TB, or tStep for a NextStep stage with TP = TB = 0";

  Modelica.Blocks.Interfaces.RealInput f_in(unit="Hz")
    "Monitored bus frequency (Hz)"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  parameter Real duStep(min=0.0) = 0.005
    "Margin inside the bounds the frequency must have had just before a pickup for it to count as an event step (zeroDelayTrip = PSSE)";
  Modelica.Blocks.Interfaces.RealInput uPre(unit="Hz")
    "Monitored frequency just before an event, from a fast tracker (used with zeroDelayTrip = PSSE)"
    annotation (Placement(transformation(extent={{-140,-80},{-100,-40}}),
        iconTransformation(extent={{-140,-80},{-100,-40}})));
  Modelica.Blocks.Interfaces.BooleanOutput trip
    "Stage trip command (true = disconnect generator)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}}),
        iconTransformation(extent={{100,-10},{120,10}})));

  Boolean outOfBounds "True when monitored frequency violates FL or FU";
  discrete Integer delayFlag(start=0, fixed=true)
    "Delay flag (PSS/E internal ICON M+3: 0 = idle, 1 = delay active)";
  discrete Integer timeoutFlag(start=0, fixed=true)
    "Timeout flag (PSS/E internal ICON M+4: 0 = not timed out, 1 = pickup timed out / latched)";
  discrete Integer timerStatus(start=0, fixed=true)
    "Timer status (PSS/E internal ICON M+5: 0 = idle, 1 = pickup timing, 2 = breaker timing, 3 = tripped, 4 = timed out at an event step and not tripped, as PSS/E)";
  Modelica.Units.SI.Time timerMemory
    "Timer memory (PSS/E VAR L): the time the running timer expires, 9999 when idle, the trip time after a trip";

protected
  discrete Modelica.Units.SI.Time tPU(start=9999.0, fixed=true)
    "Time the running pickup timer expires, 9999 when it is not running";
  discrete Modelica.Units.SI.Time tBR(start=9999.0, fixed=true)
    "Time the running breaker timer expires, 9999 when it is not running";
  discrete Modelica.Units.SI.Time tTrip(start=9999.0, fixed=true)
    "Trip time, 9999 before a trip";

initial equation
  assert(FL < FU, "FRQTPATStage: Lower frequency threshold FL must be strictly less than upper frequency threshold FU");

equation
  outOfBounds = (f_in < FL) or (f_in > FU);
  trip = (timerStatus == 3);
  timerMemory = if timerStatus == 1 then tPU elseif timerStatus == 2 then tBR elseif timerStatus == 3 then tTrip else 9999.0;

algorithm
  when initial() then
    if outOfBounds then
      if TP <= 0.0 and TBe <= 0.0 then
        timerStatus := 3;
        delayFlag := 0;
        timeoutFlag := 1;
        tTrip := time;
      elseif TP <= 0.0 then
        timerStatus := 2;
        delayFlag := 1;
        timeoutFlag := 1;
        tBR := time + TBe;
      else
        timerStatus := 1;
        delayFlag := 1;
        timeoutFlag := 0;
        tPU := time + TP;
      end if;
    else
      timerStatus := 0;
      delayFlag := 0;
      timeoutFlag := 0;
    end if;
  elsewhen pre(timerStatus) == 1 and time >= pre(tPU) then
    tPU := 9999.0;
    if TBe <= 0.0 then
      timerStatus := 3;
      delayFlag := 0;
      timeoutFlag := 1;
      tTrip := time;
    else
      timerStatus := 2;
      delayFlag := 1;
      timeoutFlag := 1;
      tBR := time + TBe;
    end if;
  elsewhen pre(timerStatus) == 2 and time >= pre(tBR) then
    tBR := 9999.0;
    timerStatus := 3;
    delayFlag := 0;
    timeoutFlag := 1;
    tTrip := time;
  elsewhen outOfBounds then
    if pre(timerStatus) == 0 then
      if TP <= 0.0 and TBe <= 0.0 then
        if zeroDelayTrip == ZeroDelayTrip.PSSE and uPre >= FL + duStep and uPre <= FU - duStep then
          timerStatus := 4;
          delayFlag := 0;
          timeoutFlag := 1;
        else
          timerStatus := 3;
          delayFlag := 0;
          timeoutFlag := 1;
          tTrip := time;
        end if;
      elseif TP <= 0.0 then
        timerStatus := 2;
        delayFlag := 1;
        timeoutFlag := 1;
        tBR := time + TBe;
      else
        timerStatus := 1;
        delayFlag := 1;
        timeoutFlag := 0;
        tPU := time + TP;
      end if;
    end if;
  elsewhen not outOfBounds then
    if pre(timerStatus) == 1 then
      timerStatus := 0;
      delayFlag := 0;
      timeoutFlag := 0;
      tPU := 9999.0;
    end if;
  end when;

  annotation (
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}), graphics={
      Rectangle(
        extent={{-100,100},{100,-100}},
        lineColor={28,108,200},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
      Text(
        extent={{-90,45},{90,-5}},
        textColor={28,108,200},
        textStyle={TextStyle.Bold},
        textString="81U/81O"),
      Text(
        extent={{-90,-15},{90,-55}},
        textColor={0,0,255},
        textString="Stage"),
      Text(
        extent={{-150,150},{150,110}},
        textColor={64,64,64},
        textString="%name")}),
    Documentation(info="<html>
<p>Single-stage timing and latching block used as an array element inside <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT\">FRQTPAT</a>. With <code>TP = TB = 0</code>, <code>zeroDelayTrip</code> and the input <code>uPre</code> decide what a pickup does (FRQTPAT's Documentation, \"Stages with TP = TB = 0\").</p>
<p>Each timer is held as the time it expires, <code>tPU</code> for the pickup timer and <code>tBR</code> for the breaker timer, 9999 while it is not running, so that the expiry condition of a timer that is not running is false; a condition that is already true when its timer is started within an event can otherwise be taken as an expiry in the same event.</p>
<p>Only one branch of a <code>when</code> statement runs at an event: the first whose condition becomes true there. The expiries of the timers therefore come before the crossings of the band: the condition of an expiry that is passed over stays true and is not taken later, so that the stage would never trip, while a crossing that is passed over changes nothing. Leaving the band acts only on an idle stage, where no timer runs; returning inside acts only on a stage timing its pickup. So, when the signal leaves the band at the instant the breaker timer expires, the stage trips; when it returns inside the band at the instant the pickup timer expires, the stage latches: a time outside the band of exactly <code>TP</code> counts as <code>TP</code>. Such coincidences happen with a signal held over a sample period and a pickup or breaker time that is a multiple of that period.</p>
</html>"));
end FRQTPATStage;
