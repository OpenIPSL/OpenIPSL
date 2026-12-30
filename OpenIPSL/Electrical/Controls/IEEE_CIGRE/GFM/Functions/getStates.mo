within OpenIPSL.Electrical.Controls.IEEE_CIGRE.GFM.Functions;
impure function getStates "Read the DLL states of an instance: the states its next step starts from"
  input Instance dll "DLL instance";
  input Integer n "Number of states to read (36)";
  output Real x[n] "The 36 double states of the model, in the order of its DoubleStates array";
  output Integer status "0 ok, -1 NULL instance, -2 size mismatch (x is then zero)";
  external "C" status = GFM_GFL_IBR_oipsl_getStates(dll, x, n)
    annotation (Library="GFM_GFL_IBR", LibraryDirectory="modelica://OpenIPSL/Resources/Library");
  annotation (Documentation(info="<html>
<p>
Copies the state arrays of the instance into <code>x</code>: for this model its 36 double states (it has no float or
int states). Called after <a href=\"modelica://OpenIPSL.Electrical.Controls.IEEE_CIGRE.GFM.Functions.step\">step</a>,
these are the states the next step starts from. Handed to the constructor of
<a href=\"modelica://OpenIPSL.Electrical.Controls.IEEE_CIGRE.GFM.Instance\">Instance</a> as <code>initialStates</code>,
they make a new instance continue from here. The function is <code>impure</code> because its result depends on when
it is called; it does not change the instance. The count is passed as the <code>Integer</code> input <code>n</code>,
which the Modelica Language Specification 3.6, section 12.9.1.1, passes to C as <code>int</code>, the type the adapter
declares for it.
</p>
</html>"));
end getStates;
