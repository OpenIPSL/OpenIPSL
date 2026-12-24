within OpenIPSL.Tests.Controls.PSSE.ES;
model ST5BMovingLimit "SMIB system with ST5B on a regulator limit that follows the terminal voltage through a fault"
  extends OpenIPSL.Tests.Controls.PSSE.ES.ST5B(
    sT5B(
      T_1=0.2));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p>The network and the machine of <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.ST5B\">ST5B</a>, with <code>T_1
= 0.2</code> s as the time constant of the last lag. The fault is that of the test it extends, from 2.0 to 2.15 s.</p>
<p>The regulator reaches its limit <code>V_RMAX*V_T</code> at 2.07 s, during the fault. The limit follows the terminal
voltage down and, when the fault is cleared, up again. The output of the lag must stay on the limit during the fault
and move on from there with the time constant <code>T_1</code>. If its state runs past the limit instead, the output
jumps up with the limit when the fault is cleared.</p>
<p>PSS/E 36.2.1 with the same data gives a field voltage of 2.485 pu 20 ms after the fault is cleared, and 3.694 pu is
what a lag that runs past its limit gives. Over the 10 s of the run, 5 ms before and after each switching of the fault
left out, the field voltage agrees with PSS/E within 3.1e-3 pu in Dymola 2026x Refresh 1 and OpenModelica 1.27.1
(DASSL, tolerance 1e-6); two PSS/E runs with time steps of 0.25 and 0.125 ms differ by 2.6e-3 pu.
PSS/E's times are read from its own time column.</p>
<p>Variables of interest: <code>sT5B.EFD</code>, and <code>y</code>, <code>state</code> and <code>outMax</code> of
<code>sT5B.simpleLagLimVar</code>.</p>
</html>"));
end ST5BMovingLimit;
