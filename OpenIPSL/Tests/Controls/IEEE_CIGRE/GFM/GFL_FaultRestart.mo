within OpenIPSL.Tests.Controls.IEEE_CIGRE.GFM;
model GFL_FaultRestart "GFL_Fault continued from a state snapshot at 1.5 s: the same power step and voltage dip without the start-up"
  extends GFL_Fault(gFM_GFL_IBR(
      x_start={
        -0.00716469456302749,-0.01889128921473792,566.0173906501255,0.0011741697034258758,
        -0.00365436709329909,-0.0012685688719252797,0.020590845545621895,0.0,
        0.5030897445943832,0.0,0.0,-0.012310919856755495,
        0.999974511999617,1.8019368998116635e-07,0.999974333003604,0.0,
        0.0,-0.0010145765774179916,0.00716469456302749,0.5016480234533158,
        0.5016535973932095,0.005201217869069588,0.005204417987556137,-0.018890652423876497,
        0.999974691952411,-0.007139525244452827,2.5281566925031108e-05,-0.007114355560477977,
        0.5015837453481706,0.5015908128455708,-7.109321338262376e-06,0.5015978827616023,
        -0.00876117445775983,-0.008778206370034906,1.7026365019150366e-05,-0.008795239239891613},
      inductor(i(start=-719.9218123045994)),
      inductor1(i(start=119.0923224154565)),
      inductor2(i(start=600.8295282084677))));
  annotation (
    Documentation(info="<html>
<p>
<a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.GFM.GFL_Fault\">GFL_Fault</a>, started at 1.5 s from a state
snapshot instead of at 0 s from rest: the active power step at 2.000005 s and the voltage dip at 5.000005 s are the
same, and the result from 1.5 s on should be that of <code>GFL_Fault</code>. It shows the state snapshot of
<a href=\"modelica://OpenIPSL.Electrical.Controls.IEEE_CIGRE.GFM.GFM_GFL_IBR\">GFM_GFL_IBR</a> (its parameters
<code>x_start</code> and <code>statesOutput</code>).
</p>
<ul>
<li><code>gFM_GFL_IBR.x_start</code>: the 36 double states of the DLL just before its call at 1.5 s, i.e.
<code>gFM_GFL_IBR.x</code> of <code>GFL_Fault</code> simulated with <code>gFM_GFL_IBR.statesOutput = true</code>, at
the last instant before 1.5 s.</li>
<li>The start values of the three filter inductor currents (A): their values at 1.5 s in the same run. They are the
only continuous states of the converter's circuit that are not fixed by the grid; the filter capacitor voltages equal
the source voltages, and the source's filter <code>gridWithFault.firstOrder</code> starts at its default 1 pu, its
value at 1.5 s.</li>
<li>The grid's sine sources and the reference steps are functions of the simulation time, so they continue by
themselves when the run starts at 1.5 s. 1.5 s is a multiple of the DLL sample time 1e-5 s, so the DLL is called on
the same grid as in <code>GFL_Fault</code>; its first call, at 1.5 s, continues that run.</li>
</ul>
<p>
The values were taken from an OpenModelica 1.27.1 run on Windows (double precision result file). Compare
<code>gFM_GFL_IBR.out[11]</code> (P, MW), <code>gFM_GFL_IBR.out[12]</code> (Q, Mvar) and the terminal currents with
<code>GFL_Fault</code> from 1.5 s on. The run is the same as that of <code>GFL_Fault</code> (fixed-step Euler,
1e-5 s); in OpenModelica simulate with <code>method=&quot;euler&quot;</code> and
<code>numberOfIntervals = (StopTime - StartTime)/1e-5</code> (here 430000).
</p>
<p>
The snapshot belongs to this model and its parameters: a change to the model, to its parameters or to the order of
the DLL's states, or another experiment start, makes it a different operating point, and the comparison with
<code>GFL_Fault</code> then fails. Another build of the same sources keeps it: with the libraries built for Windows,
Linux, 64-bit ARM Linux and macOS, P differs from that of <code>GFL_Fault</code> by at most 2e-8 MW in OpenModelica.
</p>
</html>"),
    experiment(
      StartTime=1.5,
      StopTime=5.8,
      Interval=0.0001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Euler",
      __Dymola_fixedstepsize=1e-05),
    __OpenModelica_simulationFlags(s="euler"));
end GFL_FaultRestart;
