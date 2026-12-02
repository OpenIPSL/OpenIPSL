within OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses;
block VTGTPATStage "Single-stage under/over-voltage trip logic for PSS/E VTGTPAT"
  parameter OpenIPSL.Types.PerUnit VL = 0.0
    "Lower voltage threshold (PSS/E CON J)";
  parameter OpenIPSL.Types.PerUnit VU = 999.0
    "Upper voltage threshold (PSS/E CON J+1)";
  parameter Modelica.Units.SI.Time TP(min=0.0) = 0.0
    "Relay pickup time (PSS/E CON J+2)";
  parameter Modelica.Units.SI.Time TB(min=0.0) = 0.05
    "Breaker opening time (PSS/E CON J+3)";

  Modelica.Blocks.Interfaces.RealInput V_in
    "Monitored bus voltage magnitude (pu)"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.BooleanOutput trip
    "Stage trip command (true = disconnect generator)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}}),
        iconTransformation(extent={{100,-10},{120,10}})));

  Boolean outOfBounds "True when monitored voltage violates VL or VU";
  discrete Integer delayFlag(start=0, fixed=true)
    "Delay flag (PSS/E internal ICON M+3: 0 = idle, 1 = delay active)";
  discrete Integer timeoutFlag(start=0, fixed=true)
    "Timeout flag (PSS/E internal ICON M+4: 0 = not timed out, 1 = pickup timed out / latched)";
  discrete Integer timerStatus(start=0, fixed=true)
    "Timer status (PSS/E internal ICON M+5: 0 = idle, 1 = pickup timing, 2 = breaker timing, 3 = tripped)";
  Modelica.Units.SI.Time timerMemory
    "Timer memory (PSS/E VAR L: elapsed time in active timing stage)";

protected
  discrete Modelica.Units.SI.Time tStart(start=0.0, fixed=true)
    "Time instant when current voltage violation started";
  discrete Modelica.Units.SI.Time tPickup(start=0.0, fixed=true)
    "Time instant when pickup timer TP expired";

initial equation
  assert(VL < VU, "VTGTPATStage: Lower voltage threshold VL must be strictly less than upper voltage threshold VU");

equation
  outOfBounds = (V_in < VL) or (V_in > VU);
  trip = (timerStatus == 3);
  timerMemory = if timerStatus == 1 then (time - tStart)
    elseif timerStatus == 2 then (time - tPickup)
    elseif timerStatus == 3 then TB
    else 0.0;

algorithm
  when initial() then
    if outOfBounds then
      tStart := time;
      if TP <= 0.0 and TB <= 0.0 then
        timerStatus := 3;
        delayFlag := 0;
        timeoutFlag := 1;
        tPickup := time;
      elseif TP <= 0.0 then
        timerStatus := 2;
        delayFlag := 1;
        timeoutFlag := 1;
        tPickup := time;
      else
        timerStatus := 1;
        delayFlag := 1;
        timeoutFlag := 0;
        tPickup := time;
      end if;
    else
      timerStatus := 0;
      delayFlag := 0;
      timeoutFlag := 0;
      tStart := time;
      tPickup := time;
    end if;
  elsewhen outOfBounds then
    if pre(timerStatus) == 0 then
      tStart := time;
      if TP <= 0.0 and TB <= 0.0 then
        timerStatus := 3;
        delayFlag := 0;
        timeoutFlag := 1;
        tPickup := time;
      elseif TP <= 0.0 then
        timerStatus := 2;
        delayFlag := 1;
        timeoutFlag := 1;
        tPickup := time;
      else
        timerStatus := 1;
        delayFlag := 1;
        timeoutFlag := 0;
      end if;
    end if;
  elsewhen pre(timerStatus) == 1 and time >= pre(tStart) + TP then
    tPickup := time;
    if TB <= 0.0 then
      timerStatus := 3;
      delayFlag := 0;
      timeoutFlag := 1;
    else
      timerStatus := 2;
      delayFlag := 1;
      timeoutFlag := 1;
    end if;
  elsewhen not outOfBounds then
    if pre(timerStatus) == 1 then
      timerStatus := 0;
      delayFlag := 0;
      timeoutFlag := 0;
    end if;
  elsewhen pre(timerStatus) == 2 and time >= pre(tPickup) + TB then
    timerStatus := 3;
    delayFlag := 0;
    timeoutFlag := 1;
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
        textString="27/59"),
      Text(
        extent={{-90,-15},{90,-55}},
        textColor={0,0,255},
        textString="Stage"),
      Text(
        extent={{-150,150},{150,110}},
        textColor={64,64,64},
        textString="%name")}),
    Documentation(info="<html>
<p>Single-stage timing and latching block used as an array element inside <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a>.</p>
</html>"));
end VTGTPATStage;
