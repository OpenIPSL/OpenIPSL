within OpenIPSL.Tests.Controls.IEEE_CIGRE;
package Generated "Wrapper packages written by the generator tb958mo.py for the two shipped IEEE/CIGRE DLLs"
  extends Modelica.Icons.ExamplesPackage;

  annotation (Documentation(info="<html>
<p>
The two packages below are the unedited output of the wrapper generator
<code>OpenIPSL/Resources/utils/tb958mo/tb958mo.py</code> for the two libraries that OpenIPSL ships
(<code>SCRX9</code> and <code>GFM_GFL_IBR</code> in <code>OpenIPSL/Resources/Library</code>). They serve two purposes:
they are the tests of the generator, and they show what the generator writes from the model information structure
of an IEEE/CIGRE DLL alone. The section &quot;Wrapping another IEEE/CIGRE DLL&quot; of the
<a href=\"modelica://OpenIPSL.Electrical.Controls.IEEE_CIGRE.README\">README</a> says how to make such a package for
another DLL.
</p>
<ul>
<li><a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.SCRX9\">SCRX9</a>: the SCRX static exciter,
7 inputs, 1 output, 8 parameters, sample time 5 ms.</li>
<li><a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.GFM_GFL_IBR_PWM_Model\">GFM_GFL_IBR_PWM_Model</a>:
the EPRI grid-forming / grid-following inverter model, 12 inputs, 12 outputs, 41 parameters, sample time 10
microseconds.</li>
</ul>
<h4>The tests</h4>
<p>
<code>Examples.OpenLoop</code> of each package feeds every input of the generated block with zero and steps the DLL
ten times from its default parameters. A run that ends without an assertion proves that the tool finds and loads the
library, that the numbers of inputs, outputs, parameters and double states of the library equal those the package
was generated for, and that the adapter steps the model. It says nothing about the behaviour of the model on a
circuit: for that see the tests <a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.SCRX9\">SCRX9</a> and
<a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.GFM\">GFM</a>, which use the hand-written application models.
The experiment annotations hold the stop time (ten samples) and the output interval (one sample); any solver will do,
because every sample is a time event.
</p>
<h4>Regenerate, do not edit</h4>
<p>
The files of the two packages are not edited by hand. From the root of an OpenIPSL checkout (on Windows; on Linux the
library is <code>OpenIPSL/Resources/Library/linux64/lib&lt;Name&gt;.so</code>, and the text written is the same), with
<code>&lt;Name&gt;</code> being <code>SCRX9</code> or <code>GFM_GFL_IBR</code>:
</p>
<pre>
python OpenIPSL/Resources/utils/tb958mo/tb958mo.py OpenIPSL/Resources/Library/win64/&lt;Name&gt;.dll
  --within OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated --out OpenIPSL/Tests/Controls/IEEE_CIGRE/Generated --force
</pre>
<p>
(one command line). With <code>--check OpenIPSL/Tests/Controls/IEEE_CIGRE/Generated/&lt;Package&gt;</code> in place of
<code>--out ... --force</code> the generator compares the package on disk with what it would write and reports
every file that differs.
</p>
<h4>Unit warnings in OpenModelica</h4>
<p>
The signal vectors <code>u</code> and <code>y_k</code> of a generated block declare one unit per element, so that a
unit checker can verify every element against its connector. OpenModelica 1.27.1 gives an array the unit of its first
element and therefore prints unit warnings on the block of <code>GFM_GFL_IBR_PWM_Model</code>, whose vectors mix
units; they do not change the results. The generator's option <code>--units-hidden</code> writes a block without
them.
</p>
</html>"));
end Generated;
