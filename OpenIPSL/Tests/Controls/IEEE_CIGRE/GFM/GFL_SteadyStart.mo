within OpenIPSL.Tests.Controls.IEEE_CIGRE.GFM;
model GFL_SteadyStart "GFL_Fault started at steady state from a state snapshot: the same power step and voltage dip without the start-up"
  extends GFL_Fault(gFM_GFL_IBR(
      x_start={
        -1.0134711253900094e-09,3.995943819375181e-07,4524.417019837351,2.3815706073904153e-09,
        -0.004007112988555189,1.4187980901247954e-08,0.020446646269374227,0.0,
        0.5003726514228788,0.0,0.0,-0.002283052349211549,
        0.9999999990544736,-9.455243110512264e-10,0.999999999754142,0.0,
        0.0,-8.916900551270146e-11,1.0134711253900094e-09,0.49999996342832376,
        0.49999996500572386,1.6751352675724477e-09,1.3148089448328035e-09,3.997736753618658e-07,
        0.9999999993003434,2.397595514050688e-10,2.5372388040738195e-10,1.2501507976973394e-09,
        0.49999996103614724,0.4999999609620426,-2.661681089267765e-09,0.49999996355125276,
        2.730903336800594e-09,5.973058488665175e-10,6.289567112138244e-10,-2.18187079386413e-09},
      inductor(i(start=-721.406176219406)),
      inductor1(i(start=125.61476222065912)),
      inductor2(i(start=595.791452308262))));
  annotation (
    Documentation(info="<html>
<p>
<a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.GFM.GFL_Fault\">GFL_Fault</a>, started at 0 s at steady state
from a state snapshot instead of from rest: the active power step at 2.000005 s and the voltage dip at 5.000005 s are
at the same times as in <code>GFL_Fault</code>, and from the DLL's first call at 0 s P stays at 5 MW until the step. It shows the state snapshot of
<a href=\"modelica://OpenIPSL.Electrical.Controls.IEEE_CIGRE.GFM.GFM_GFL_IBR\">GFM_GFL_IBR</a> (its parameter
<code>x_start</code>) used to skip the start-up of the converter.
</p>
<p>
The snapshot comes from a run that settles longer than <code>GFL_Fault</code> does before its first event:
</p>
<ul>
<li><code>GFL_Fault</code> with the power step and the voltage dip moved after 12 s (<code>Pref.startTime</code> and
<code>gridWithFault.FaultTime</code>) and <code>gFM_GFL_IBR.statesOutput = true</code>, simulated from 0 s to 12 s with Euler at 1e-5 s and an output every
1e-5 s (in OpenModelica <code>numberOfIntervals = 1200000</code>). At 12 s P is 5 MW within 1e-6 MW.</li>
<li><code>gFM_GFL_IBR.x_start</code>: the 36 double states of the DLL just before its call at 12 s, i.e.
<code>gFM_GFL_IBR.x</code> at 11.99999 s, after the DLL call there.</li>
<li>The start values of the three filter inductor currents (A): their values at 12 s in the same run. They are the
only continuous states of the converter's circuit that are not fixed by the grid; the filter capacitor voltages equal
the source voltages, and the source's filter <code>gridWithFault.firstOrder</code> starts at its default 1 pu, its
value at 12 s.</li>
<li>12 s is 720 periods of the 60 Hz grid, so the sine sources have at 0 s the phase they had at 12 s; the DLL does
not read the simulation time, and it is called at multiples of its sample time 1e-5 s counted from 0 s, so at 0 s as
at 12 s.</li>
</ul>
<p>
The values were taken from an OpenModelica 1.27.1 run on Windows (double precision result file). Compare
<code>gFM_GFL_IBR.out[11]</code> (P, MW) with <code>GFL_Fault</code>: from the DLL's first call at 0 s to 2 s it stays
at 5 MW (the result's initial row at 0 s, before that call, holds the start value 0 of the outputs) while
<code>GFL_Fault</code> starts from rest; after the step the two differ by up to about 6e-3 MW, because
<code>GFL_Fault</code> has not fully settled at 2 s (P = 5.004 MW), and by less than 1e-6 MW at 5.8 s. The run is
the same as that of <code>GFL_Fault</code> (fixed-step Euler, 1e-5 s); in OpenModelica simulate with
<code>method=&quot;euler&quot;</code> and <code>numberOfIntervals = 580000</code>.
<a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.GFM.GFL_FaultRestart\">GFL_FaultRestart</a> shows that a
run restarted from a snapshot continues the original run.
</p>
<p>
The snapshot belongs to this model and its parameters: a change to the model, to its parameters or to the order of
the DLL's states makes it a different operating point, and the start is then no longer at steady state. Another build
of the same sources keeps it: with the libraries built for Windows, Linux, 64-bit ARM Linux and macOS, P stays within
1.5e-6 MW of 5 MW before the step in OpenModelica. It can start another experiment only at a
time on both clocks of the run: a multiple of 1/60 s, so that the grid's sine sources have the phase they had at 12 s,
and a multiple of the DLL sample time 1e-5 s, so that the first DLL call is at the start. Both hold at multiples of
0.05 s before the first event. In OpenModelica, a start at 0.05 s keeps P within 1.5e-6 MW of 5 MW, as the start at
0 s does; a start at 1/60 s puts the first DLL call 3.3 &mu;s late, and P departs from 5 MW by 0.04 MW.
</p>
</html>"),
    experiment(
      StopTime=5.8,
      Interval=0.0001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Euler",
      __Dymola_fixedstepsize=1e-05),
    __OpenModelica_simulationFlags(s="euler"));
end GFL_SteadyStart;
