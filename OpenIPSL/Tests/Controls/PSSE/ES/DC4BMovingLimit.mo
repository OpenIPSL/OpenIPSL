within OpenIPSL.Tests.Controls.PSSE.ES;
model DC4BMovingLimit "SMIB system with DC4B on a regulator limit that follows the terminal voltage through a fault"
  extends OpenIPSL.Tests.Controls.PSSE.ES.DC4B(
    dC4B(
      T_R=0,
      K_PR=80,
      K_IR=20,
      K_DR=20,
      T_DR=0.01,
      V_RMAX=2.7,
      V_RMIN=0,
      K_A=1,
      T_A=0.2,
      K_E=1,
      T_E=0.8,
      K_F=0,
      T_F=1,
      E_1=1.75,
      S_EE_1=0.08,
      E_2=2.33,
      S_EE_2=0.27));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p>The network and the machine of <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.DC4B\">DC4B</a>, with the
sample data of the type DC4B in IEEE Std. 421.5 (the record <code>Data.PowerPlant.IEEE421.ESData.DC.DC4B1</code>). The
fault is that of the test it extends, from 2.0 to 2.15 s.</p>
<p>The regulator reaches its limit <code>V_RMAX*V_T</code> at 2.04 s, during the fault. The limit follows the terminal
voltage down and, when the fault is cleared, up again. The output of the lag must stay on the limit during the fault
and move on from there with the time constant <code>T_A</code>. If its state runs past the limit instead, the output
jumps up with the limit when the fault is cleared.</p>
<p>PSS/E 36.2.1 with the same data gives a field voltage of 1.388 pu 0.1 s after the fault is cleared, and 1.404 pu is
what a lag that runs past its limit gives. Over the 10 s of the run, 5 ms before and after each switching of the fault
left out, the field voltage agrees with PSS/E within 1.0e-3 pu in Dymola 2026x Refresh 1 and OpenModelica 1.27.1
(DASSL, tolerance 1e-6); two PSS/E runs with time steps of 0.25 and 0.125 ms differ by 1.9e-3 pu.
PSS/E's times are read from its own time column.</p>
<p>In OpenModelica this also needs the integrator of <code>PID_No_Windup</code>, the block before the lag, to stop while
the PID is on its limit. Where it runs on (OpenIPSL issue #483), the field voltage is 0.23 pu off.</p>
<p>Variables of interest: <code>dC4B.EFD</code>, and <code>y</code>, <code>state</code> and <code>outMax</code> of
<code>dC4B.simpleLagLimVar</code>.</p>
</html>"));
end DC4BMovingLimit;
