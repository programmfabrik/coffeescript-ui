```div-parameter
## Parameter FileUpload
|	Parameter			|			Format			|	Default					|	Mandatory	|	Description				| 
|		---				|			---				|	:---:					|	:---:		|		---					|
|	url	|	<dt>&lt;String&gt;	|	-	|	yes	|	Lorem	|
|	name	|	<dt>&lt;String&gt;	|	CUI.defaults.FileUpload.nam	|	no	|	Lorem	|
|	headers	|	<dt>&lt;PlainObject&gt; or function(file)	|	-	|	no	|	Request headers. A function is called for every file sent.	|
|	parallel	|	<dt>&lt;Integer&gt; >= 1	|	2	|	no	|	Lorem	|


## Callbacks FileUpload
|	Parameter			|			Format			|	Default					|	Mandatory	|	Description				| 
|		---				|			---				|	:---:					|	:---:		|		---					|
|	onAdd	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onBatchQueued	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onBatchDone	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onProgress	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onDone	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onUpdate	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onDequeue	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onRemove	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onFail	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onAlways	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onBeforeDone	|	<dt>function()	|	-	|	no	|	Lorem	|
|	onBeforeFail	|	<dt>function(file)	|	-	|	no	|	Return a promise which resolves to send the file again, otherwise the file fails.	|
```

@@include(../../../core/element/element_p.md)