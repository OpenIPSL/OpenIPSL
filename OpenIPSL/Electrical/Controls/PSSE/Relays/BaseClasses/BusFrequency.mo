within OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses;
model BusFrequency "Bus frequency at a zero-current pin, as PSS/E computes BSFREQ: the angle's derivative through a first-order lag, angle jumps excluded"
  outer OpenIPSL.Electrical.SystemBase SysData "System base power and nominal frequency";
  parameter Modelica.Units.SI.Time Tf(min=1e-4) = 0.04 "Filter time constant (PSS/E: REALAR(4) of dynamics_solution_param_2)";
  parameter Modelica.Units.SI.Time Tj(min=1e-6) = 1e-4 "Time constant of the fast angle tracker that detects a jump"
    annotation (Dialog(tab="Advanced"));
  parameter Modelica.Units.SI.Angle dthJump(min=1e-6) = 0.005 "Smallest angle step treated as a jump"
    annotation (Dialog(tab="Advanced"));
  OpenIPSL.Interfaces.PwPin p "Monitored bus"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  Modelica.Blocks.Interfaces.RealOutput f(unit="Hz") "Bus frequency (Hz)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  OpenIPSL.Types.Angle phi "Filtered bus voltage angle (the filter state)";
  OpenIPSL.Types.Angle psi "Fast tracker of the bus voltage angle (jump detection)";
  Modelica.Units.SI.Frequency df "Bus frequency deviation (Hz)";
  discrete Modelica.Units.SI.Angle dJump(start=0, fixed=true) "Last angle jump excluded";
protected
  Modelica.Units.SI.Angle e = atan2(p.vi*cos(phi) - p.vr*sin(phi), p.vr*cos(phi) + p.vi*sin(phi)) "Bus voltage angle minus phi";
  Modelica.Units.SI.Angle ej = atan2(p.vi*cos(psi) - p.vr*sin(psi), p.vr*cos(psi) + p.vi*sin(psi)) "Bus voltage angle minus psi";
  Boolean jump = abs(ej) > dthJump "The angle is a jump away from the tracker";
  Boolean remove(start=false, fixed=true) "Becomes true again in the same event as long as a jump is left";
initial equation
  phi = atan2(p.vi, p.vr);
  psi = phi;
equation
  p.ir = 0.0;
  p.ii = 0.0;
  der(phi) = e/Tf;
  der(psi) = ej/Tj;
  df = if abs(ej) > dthJump then (e - ej)/(2*Modelica.Constants.pi*Tf) else e/(2*Modelica.Constants.pi*Tf)
    "At an event step, the value after the step is removed, so that df does not jump within the event iteration";
  f = SysData.fn + df;
  remove = jump and not pre(remove);
  when remove then
    dJump = ej;
    reinit(phi, phi + dJump);
    reinit(psi, psi + dJump);
  end when;
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,255}), Text(extent={{-80,40},{80,-40}}, textString="f")}),
    Documentation(info="<html>
<p>Frequency of the voltage at bus <code>p</code> as PSS&reg;E computes its bus frequency deviation (BSFREQ): the derivative of the bus voltage angle through a first-order lag of time constant <code>Tf</code>,</p>
<pre>  df = 1/(2*pi) * s/(1 + s*Tf) * theta</pre>
<p>with every step of the angle at an event (a fault applied or cleared, a line or a generator tripped, a load switched) left out, as PSS&reg;E leaves it out: the filter state <code>phi</code> is moved by the same step, so <code>df</code> does not jump. Without this, an angle step <code>dtheta</code> adds <code>dtheta/(2*pi*Tf)</code> to <code>df</code>, decaying with <code>Tf</code> (0.2 Hz for 0.05 rad with <code>Tf</code> = 0.04 s), which can make a frequency relay pick up when the frequency has not moved.</p>
<p>A step is detected by a fast tracker <code>psi</code> of the angle (time constant <code>Tj</code>): at an event the difference between the angle and <code>psi</code> exceeds <code>dthJump</code>, and that difference, the angle after the event minus <code>psi</code>, the angle just before it, is removed from <code>phi</code> and added to <code>psi</code>. Within the event, before the state is moved, <code>df</code> is computed from <code>e - ej</code>, its value after the move, so that a relay reading <code>f</code> never sees the step, not even for one event iteration. The step is taken from the tracker, not from <code>pre()</code> of the bus voltage, so that it does not depend on how a tool iterates at an event; the tracker's lag, <code>2*pi*df*Tj</code>, is the error this leaves (about 1e-3 rad at 2 Hz). A continuous change of the angle moves the tracker by less than <code>dthJump</code> as long as the frequency deviation stays below <code>dthJump/(2*pi*Tj)</code> (8 Hz with the defaults). Beyond that the detector takes the turning angle for steps and removes them, and <code>f</code> is wrong: at a deviation of 9 Hz it shows 5.3 Hz, at 12 Hz 4.6 Hz. For such cases raise <code>dthJump</code> or lower <code>Tj</code>: with <code>dthJump</code> = 0.01 the limit is 16 Hz. A step smaller than <code>dthJump</code> is not removed and adds at most <code>dthJump/(2*pi*Tf)</code> (0.02 Hz with the defaults).</p>
<p>If the angle steps again within the same event, because a load or a limiter switches in response to the first step, the second step is removed too, as long as it exceeds <code>dthJump</code>. <code>dJump</code> then holds the last step removed.</p>
<p>PSS&reg;E's default <code>Tf</code> measured in PSS&reg;E 36.2.1 is 0.04 s; it is set with REALAR(4) of <code>dynamics_solution_param_2</code>.</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\"><tr>
<td><p>Last update</p></td>
<td><p>2026-12-28 by <a href=\"https://github.com/hubertus65\">@hubertus65</a>, see Revisions</p></td>
</tr>
<tr>
<td><p>Revisions</p></td>
<td><p>2026-12-28: a second angle step within one event is removed as well. Before, it stayed in the frequency: a step of 0.0056 rad gave an
error of 0.022 Hz, which decayed with <code>Tf</code>.</p>
<p>2026-12-28: the documentation states what happens beyond a deviation of 8 Hz.</p></td>
</tr>
</table>
</html>"));
end BusFrequency;
