within OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.GFM_GFL_IBR_PWM_Model;
class Instance "Handle to one instance of the IEEE/CIGRE DLL model GFM-GFL-IBR-PWM-Model"
  extends ExternalObject;

  function constructor "Create one DLL instance: write parameters, initial inputs and initial outputs, run Model_CheckParameters and Model_Initialize, optionally write the DLL states of an earlier run"
    input Real parameters[41] "The 41 DLL parameters in the order of ParametersInfo (see Parameters)";
    input Real initialInputs[12] "The 12 scalar inputs at time zero in the DLL's order and units: Va (kV), Vb (kV), Vc (kV), Ia (kA), Ib (kA), Ic (kA), IaL1 (kA), IbL1 (kA), IcL1 (kA), Pref (MW), Qref (Mvar), Vref (pu)";
    input Real initialOutputs[12] "The 12 scalar outputs at time zero in the DLL's order and units: Ea (kV), Eb (kV), Ec (kV), Idref (pu), Id (pu), Iqref (pu), Iq (pu), Vd (pu), Vq (pu), Freq_pll (Hz), Pout (MW), Qout (Mvar)";
    input Integer simToolMode "SimTool_EMT_RMS_Mode of the standard: 1 for EMT, 2 for RMS";
    input Real initialStates[:] = fill(0.0, 0) "DLL states to continue from (36 values: double, then float, then int states, as Functions.getStates returns them), written after Model_Initialize; empty (the default): start from Model_Initialize";
    input Integer nParameters = size(parameters, 1) "Number of parameters, passed to C as int (leave the default)";
    input Integer nInputs = size(initialInputs, 1) "Number of initial inputs, passed to C as int (leave the default)";
    input Integer nOutputs = size(initialOutputs, 1) "Number of initial outputs, passed to C as int (leave the default)";
    output Instance dll "Opaque handle; NULL when the DLL refuses the data, the reason is written to the standard error stream";
    external "C" dll = GFM_GFL_IBR_oipsl_createWithStates(parameters, nParameters, initialInputs, nInputs, initialOutputs, nOutputs, simToolMode, initialStates, size(initialStates, 1))
      annotation (Library="GFM_GFL_IBR", LibraryDirectory="modelica://OpenIPSL/Resources/Library");
    annotation (Documentation(info="<html>
<p>
Calls <code>GFM_GFL_IBR_oipsl_createWithStates</code> of the OpenIPSL adapter compiled into the library. The adapter allocates the instance and its signal blocks laid out from <code>Model_GetInfo()</code>, converts the parameters to the data types of <code>ParametersInfo</code>, writes the initial inputs and outputs, sets <code>SimTool_EMT_RMS_Mode</code> and calls <code>Model_CheckParameters</code> and <code>Model_Initialize</code> of the IEEE/CIGRE model.
</p>
<p>
If <code>initialStates</code> is not empty, the adapter then writes it into the state arrays, before the first <code>Model_Outputs</code>, so that the instance continues an earlier run instead of starting from <code>Model_Initialize</code> (a state snapshot, see the block). A vector of another length than the 36 states makes the adapter refuse the instance: it returns NULL and writes the reason to the standard error stream.
</p>
<p>
The counts of the three fixed-size arrays are <code>Integer</code> inputs whose defaults are the sizes of the arrays. The Modelica Language Specification 3.6, section 12.9.1.1, passes an <code>Integer</code> to C as <code>int</code>, the type the adapter declares for them, while an argument written as <code>size(&hellip;)</code> is passed as <code>size_t</code>. System Modeler 15.0 passes the <code>size(&hellip;)</code> of an array declared with a fixed size as <code>int</code> instead; on Windows x64 the later of the nine arguments are 8-byte stack slots, and a <code>size_t</code> count would read an undefined upper half. <code>Integer</code> counts are <code>int</code> in every tool. The count of <code>initialStates</code>, declared <code>[:]</code>, is passed as <code>size(initialStates, 1)</code>, which every tool passes as <code>size_t</code>, the type the adapter declares for it: it is taken from the vector itself, so that no call can pass another count.
</p>
</html>"));
  end constructor;

  function destructor "Release the DLL instance (Model_Terminate, then free)"
    input Instance dll "DLL instance";
    external "C" GFM_GFL_IBR_oipsl_free(dll)
      annotation (Library="GFM_GFL_IBR", LibraryDirectory="modelica://OpenIPSL/Resources/Library");
    annotation (Documentation(info="<html>
<p>
Calls <code>GFM_GFL_IBR_oipsl_free</code>, which runs <code>Model_Terminate</code> and frees every block the constructor allocated. A NULL handle is a no-op.
</p>
</html>"));
  end destructor;

  annotation (
    Icon(graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={28,108,200},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-90,40},{90,-40}},
          textColor={28,108,200},
          textString="DLL"),
        Text(
          extent={{-100,-50},{100,-90}},
          textColor={0,0,0},
          textString="GFM_GFL_IBR")}),
    Documentation(info="<html>
<p>
External object holding one instance of the IEEE/CIGRE DLL model <strong>GFM-GFL-IBR-PWM-Model</strong> (version 1.1.0.0, DLL interface 1.1.0.0). Every external function of this package binds to the library <code>GFM_GFL_IBR</code> in <code>OpenIPSL/Resources/Library/&lt;platform&gt;/</code> through <code>annotation(Library=&quot;GFM_GFL_IBR&quot;, LibraryDirectory=&quot;modelica://OpenIPSL/Resources/Library&quot;)</code>.
</p>
<p>
The standard's own entry points (<code>Model_GetInfo</code>, <code>Model_Outputs</code>, ...) are never called from Modelica, because every IEEE/CIGRE DLL exports the same names; the library also exports the OpenIPSL adapter with the prefix <code>GFM_GFL_IBR_oipsl_</code>, which drives the model through the standard API. The standard has no Model_Info field that says whether a DLL may be instantiated more than once in one process; the adapter creates one independent instance per <code>Instance</code> as long as the model keeps its state in the TB 958 state arrays of the instance. This model declares 0 int, 0 float and 36 double states in those arrays. Its GeneralInformation text says nothing about instances.
</p>
<p>
Generated by <code>tb958mo.py</code> 0.5.0 (2026-12-18) from <code>Model_GetInfo()</code> of the library <code>GFM_GFL_IBR</code> (Model_Info fingerprint <code>b2dcbf2690acc11da4b0bf3835fec0c28be5cda9dee67fcb866e96b92cef6f89</code>). Regenerate rather than edit.
</p>
</html>"));
end Instance;
