within OpenIPSL.Electrical.Events;
model PwFaultSmooth
  "Shunt fault whose admittance rises from t1 on and decays from t2 on, both with the time constant Tc"
  OpenIPSL.Interfaces.PwPin p annotation (Placement(transformation(extent={{-80,-10},{-60,10}}),
        iconTransformation(extent={{-80,-10},{-60,10}})));
  parameter OpenIPSL.Types.PerUnit R = 1e-5 "Resistance";
  parameter OpenIPSL.Types.PerUnit X = 1e-3 "Reactance";
  parameter OpenIPSL.Types.Time t1 = 5   "Start time of the fault";
  parameter OpenIPSL.Types.Time t2 = 5.6 "Start of the clearing";
  parameter OpenIPSL.Types.Time Tc=1e-4 "Time constant of the application and of the clearing";
  Real k(start=0, fixed=true) "Fraction of the fault admittance connected; keep its start value at 0 (see Documentation)";
initial equation
  assert(R*R + X*X > 0, "PwFaultSmooth needs a fault impedance R + jX other than zero; use PwFault for a bolted fault");
  assert(Tc > 0, "PwFaultSmooth needs a time constant Tc > 0");
  assert(t2 > t1, "PwFaultSmooth needs t2 > t1: the clearing starts after the fault is applied");
  assert(t2 - t1 >= 10*Tc, "PwFaultSmooth: the fault is shorter than 10*Tc, so its admittance does not reach the full value", AssertionLevel.warning);
equation
  der(k) = if time < t1 then 0 elseif time < t2 then (1 - k)/Tc else -k/Tc "Rises to 1 from t1 on, decays to 0 from t2 on";
  assert(not initial() or noEvent(time < t1), "PwFaultSmooth starts without its fault, so t1 must be after the start time of the simulation");
  p.ir = k*(R*p.vr + X*p.vi)/(R*R + X*X) "Real part of the fault current";
  p.ii = k*(R*p.vi - X*p.vr)/(R*R + X*X) "Imaginary part of the fault current";
  annotation (Icon(coordinateSystem(preserveAspectRatio=true, extent={{-60,-60},{60,60}}),
      graphics={Rectangle(extent={{-60,60},{60,-60}}, lineColor={0,0,255}),
        Rectangle(extent={{-20,10},{20,-10}},
                                            lineColor={0,0,255},
                                                               fillColor={215,215,
              215},
          fillPattern=FillPattern.Solid,
          radius=2.5),
        Line(points={{20,0},{40,0},{40,-40}},   color={0,0,255},
          smooth=Smooth.Bezier),
        Line(points={{28,-44},{52,-44}}, color={0,0,255}),
        Line(points={{30,-48},{50,-48}}, color={0,0,255}),
        Line(points={{34,-52},{48,-52}}, color={0,0,255}),
        Line(points={{36,-56},{44,-56}}, color={0,0,255}),
        Rectangle(extent={{-30,2},{-20,-2}},  lineColor={0,0,255},
                                                                 fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          radius=0.5),
        Line(points={{-4,20},{6,-4},{-10,2},{4,-22}},    color={255,0,0}, thickness=0.5,
          smooth=Smooth.Bezier),
        Text(extent={{-110,110},{110,70}}, textColor={0,0,255}, textString="%name"),
                         Line(
          points={{-2,-20},{4,-22},{4,-16}},
          color={255,0,0},
          smooth=Smooth.None)}),
    Documentation(info="<html>
<p>This model provides a dynamic alternative to the shunt fault model <a href=\"modelica://OpenIPSL.Electrical.Events.PwFault\">PwFault</a>. From <code>t1</code> on the admittance of the fault rises exponentially towards its full value, and from <code>t2</code> on it decays, both with the time constant <code>Tc</code>, instead of a &quot;jump&quot;, i.e. instead of an algebraic transition as in <a href=\"modelica://OpenIPSL.Electrical.Events.PwFault\">PwFault</a>. The fraction <code>k</code> of the admittance that is connected is a state, so the integrator follows the application and the clearing in small steps and the network&apos;s solution is tracked continuously, from the power flow into the fault and from the fault to the operating point after it.</p>
<p>Use it where the network has almost no states (e.g., when using the <a href=\"modelica://OpenIPSL.Electrical.Buses.PVBus\">PVBus</a> models in a network with an infinite bus): there the algebraic equations after an abrupt application or clearing, as in <a href=\"modelica://OpenIPSL.Electrical.Events.PwFault\">PwFault</a>,
can have many exact solutions, and the one a tool reaches depends on the variables it iterates on. PSAT restarts that solve from the pre-fault voltages; in the cases where the gradual clearing was tested, with the fault still applied abruptly (PSAT&apos;s <code>d_014_statcom</code> and <code>d_014_twt</code>, with PV buses around an infinite bus), it reaches PSAT&apos;s solution in Dymola, OpenModelica and System Modeler. A bolted fault (R = X = 0) is not possible here; use PwFault.</p>
<p>The parameters are checked at initialization: <code>t1</code> must be after the start time of the simulation (the run starts at the power flow, without the fault), <code>t2</code> after <code>t1</code>, and <code>Tc</code> positive (zero divides by zero, a negative value lets <code>k</code> grow without limit).</p>
<p><strong>Note:</strong> Observe that with <code>Tc=1e-4</code>, after 20 <code>Tc</code>, that is 2 ms, the dynamics will have largely settled: <code>k</code> is within 1e-8 of 1 after <code>t1</code> and of 0 after <code>t2</code>. The fault reaches the fraction <code>1 - exp(-(t2 - t1)/Tc)</code> of its admittance, so keep <code>Tc</code> small against <code>t2 - t1</code>; below ten times <code>Tc</code> the model gives a warning.</p>
<p><strong>Note on the start value of <code>k</code>:</strong> keep it at 0, the default. <code>k</code> is the fraction of
the fault admittance that is connected, and it is a state that starts at its start value (<code>fixed=true</code>)
and stays there until <code>t1</code>, from where it rises to 1. Its start value therefore applies from the start of the
simulation, not only during the fault. With 0 no fault admittance is connected before <code>t1</code>, so the network starts at
the power flow solution its components were initialised for. Any other value connects that fraction of the fault
from the start of the simulation: the voltages before the fault are not the power flow voltages, and the run starts on another
operating point. Even a small value matters, because the fault admittance is large: in
<a href=\"modelica://OpenIPSL.Tests.Buses.PVBus_SMIBPSAT_SmoothFault\">Tests.Buses.PVBus_SMIBPSAT_SmoothFault</a>
(<code>X = 0.001</code> pu) a start value of 0.01 holds bus <code>FAULT</code> at 0.60 pu instead of 0.996 pu
before the fault. With a start value of 1 the whole fault is
on from the start of the simulation (bus <code>FAULT</code> at 0.015 pu), although <code>t1</code> must
still be after the start time.</p>
<p><strong>Note:</strong> Because <code>k</code> is a state, a linearisation of a model with this fault shows one more eigenvalue: 0 before <code>t1</code>, <code>-1/Tc</code> from <code>t1</code> on.</p>
</html>"));
end PwFaultSmooth;
