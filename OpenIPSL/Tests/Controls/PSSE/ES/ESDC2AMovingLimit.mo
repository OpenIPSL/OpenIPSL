within OpenIPSL.Tests.Controls.PSSE.ES;
model ESDC2AMovingLimit "SMIB system with ESDC2A on a regulator limit that follows the terminal voltage through a fault"
  extends OpenIPSL.Tests.Controls.PSSE.ES.ESDC2A(
    eSDC2A(
      T_A=0.5,
      V_RMAX=4.5,
      K_E=1),
    pwFault(t2=2.4, X=0.05));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p>The network and the machine of <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.ESDC2A\">ESDC2A</a>, with a
slower regulator (<code>T_A = 0.5</code> s), <code>V_RMAX = 4.5</code> and <code>K_E = 1</code>. The fault is longer,
from 2.0 to 2.4 s, and has a reactance of 0.05 pu, so that this regulator reaches its limit.</p>
<p>The regulator reaches its limit <code>V_RMAX*V_T</code> at 2.06 s, during the fault. The limit follows the terminal
voltage down and, when the fault is cleared, up again. The output of the lag must stay on the limit during the fault
and move on from there with the time constant <code>T_A</code>. If its state runs past the limit instead, the output
jumps up with the limit when the fault is cleared.</p>
<p>PSS/E 36.2.1 with the same data gives a field voltage of 1.949 pu 20 ms after the fault is cleared, and 1.967 pu is
what a lag that runs past its limit gives. Over the 10 s of the run, 5 ms before and after each switching of the fault
left out, the field voltage agrees with PSS/E within 1.5e-3 pu in Dymola 2026x Refresh 1 and OpenModelica 1.27.1
(DASSL, tolerance 1e-6); two PSS/E runs with time steps of 0.25 and 0.125 ms differ by 1.3e-3 pu.
PSS/E's times are read from its own time column.</p>
<p>Variables of interest: <code>eSDC2A.EFD</code>, and <code>y</code>, <code>state</code> and <code>outMax</code> of
<code>eSDC2A.simpleLagLimVar</code>.</p>
</html>"));
end ESDC2AMovingLimit;
