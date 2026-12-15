###
 * coffeescript-ui - Coffeescript User Interface System (CUI)
 * Copyright (c) 2013 - 2016 Programmfabrik GmbH
 * MIT Licence
 * https://github.com/programmfabrik/coffeescript-ui, http://www.coffeescript-ui.org
###

class CUI.FileUploadFile extends CUI.Element
	constructor: (opts) ->
		super(opts)

		@__progress =
			status: "CREATED"
			total: @_file.size
			loaded: 0
			percent: null

		@__dfr = new CUI.Deferred()
		# @__dfr.always =>
		#	console.debug @_file.name, @getStatus()
		@__promise = @__dfr.promise()

	initOpts: ->
		super()
		@addOpts
			file:
				mandatory: true
				check: (v) ->
					# avoid instanceof, so external initializers like TestCafé work
					typeof(v) == 'object'
			fileUpload:
				mandatory: true
				check: CUI.FileUpload
			batch:
				check: (v) ->
					v >= 0
			onRemove:
				check: Function
			onDequeue:
				check: Function
			# callback which can be used
			# to let the file reject or resolve
			onBeforeDone:
				check: Function
			# return a promise which resolves to send the file again
			onBeforeFail:
				check: Function

	queue: ->
		@__progress.status = "QUEUED"
		@__dfr.notify(@)
		@

	getImage: ->
		if @__imgDiv
			return @__imgDiv

		img = CUI.dom.img()[0]
		img.src = window.URL.createObjectURL(@_file)
		img.onload = (ev) =>
			if img.width < img.height
				@__imgDiv.removeClass("landscape")
				@__imgDiv.addClass("portrait")
			window.URL.revokeObjectURL(img.src)

		div = CUI.dom.div("cui-file-upload-file-img")
		CUI.dom.addClass(div, "landscape")
		@__imgDiv = CUI.dom.append(div, CUI.dom.append(CUI.dom.div(), img))

	getFile: ->
		@_file

	getFileUpload: ->
		@_fileUpload

	getPromise: ->
		@__promise

	getBatch: ->
		@_batch

	getName: ->
		@_file._relativePath or @_file.webkitRelativePath or @_file.name

	getStatus: ->
		@__progress.status

	getError: ->
		@__progress.fail

	getErrorXHR: ->
		@__progress.fail_xhr

	getData: ->
		@__progress.data

	getProgress: ->
		@__progress

	getPercent: ->
		@__progress.percent

	getInfo: ->
		s = @getStatus()
		if s in ["PROGRESS", "COMPLETED"]
			return (@getPercent() or 0)+"%"
		return s

	abort: ->
		switch @getStatus()
			when "CREATED","QUEUED"
				@__progress.status = "ABORT"
				@__dfr.reject(@)
			when "STARTED","PROGRESS","COMPLETED"
				# console.debug("FileUploadFile.abort:", @__upload)
				if @__decidingFail
					# the request is over, there is nothing left to abort
					@__fail("ABORT")
				else
					@__upload?.abort()
			when "ABORT","DEQUEUED"
				;
				# do nothing
		@

	dequeue: ->
		@__progress.status = "DEQUEUED"
		@_onDequeue?(@)
		@

	remove: ->
		if @isDone()
			@dequeue()
		else
			@abort()
		@_fileUpload.removeFile(@)
		@_onRemove?(@)
		@

	isDone: ->
		@__progress.status not in ["CREATED","QUEUED","STARTED","PROGRESS","COMPLETED"]

	isUploading: ->
		!!@__upload

	upload: (url, name, headers) ->
		# console.debug "starting upload for", @_file.name
		CUI.util.assert(not @__upload, "CUI.FileUploadFile.upload", "A file can only be uploaded once.", file: @)

		form = {}
		form[name] = @_file

		onDone = =>

		if @_file.size > 0

			xhrOpts =
				url: url
				form: form
			if headers
				xhrOpts.headers = headers

			@__upload = new CUI.XHR(xhrOpts)

			@__upload
			.start()
			.progress (type, loaded, total, percent) =>
				if type == "download"
					return

				# console.debug loaded, total, percent
				if @__progress.status == "ABORT"
					return

				if loaded == total
					@__progress.status = "COMPLETED"
				else
					@__progress.status = "PROGRESS"

				@__progress.loaded = loaded
				@__progress.total = total
				@__progress.percent = percent
				@__dfr.notify(@)
			.done (data) =>
				@__progress.data = data

				onDone = =>
					# console.debug @_file.name, "result:", @result
					@__progress.status = "DONE"
					@__upload = null
					@__dfr.resolve(@)

				if @_onBeforeDone
					CUI.decide(@_onBeforeDone(@))
					.done(onDone)
					.fail =>
						@__progress.status = "ABORT"
						@__upload = null
						@__dfr.reject(@)
				else
					onDone()

			.fail (data, status, statusText) =>
				@__progress.fail = @__upload.response()
				@__progress.fail_xhr = @__upload.getXHR()

				# "abort" may be set by jQuery
				# console.warn("FileUploadFile.fail", status, statusText)
				if statusText == "abort" or @__progress.status == "ABORT"
					@__fail("ABORT")
					return

				promise = @_onBeforeFail?(@)
				if not CUI.util.isPromise(promise)
					@__fail("FAILED")
					return

				@__decidingFail = true
				promise
				.done =>
					if @__decidingFail
						@__sendAgain()
				.fail =>
					if @__decidingFail
						@__fail("FAILED")
		else
			CUI.setTimeout
				call: =>
					# console.warn("FileUploadFile.fail, Not uploading empty file.")
					@__progress.status = "FAILED"
					@__upload = null
					@__dfr.reject(@)

		@__progress.status = "STARTED"
		@__progress.percent = 0
		@__dfr.notify(@)
		@__promise

	__fail: (status) ->
		@__decidingFail = false
		@__progress.status = status
		@__upload = null
		@__dfr.reject(@)

	__sendAgain: ->
		@__decidingFail = false
		@__upload = null
		delete(@__progress.fail)
		delete(@__progress.fail_xhr)
		@__progress.loaded = 0
		@__progress.percent = null
		@queue()
		@_fileUpload.uploadNextFiles()
