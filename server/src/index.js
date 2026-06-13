import cors from 'cors'
import dotenv from 'dotenv'
import express from 'express'
import { dirname, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { createClient } from '@supabase/supabase-js'

const __dirname = dirname(fileURLToPath(import.meta.url))
dotenv.config({ path: resolve(__dirname, '../.env') })

const app = express()
const PORT = process.env.PORT || 3001
const CLIENT_ORIGIN = process.env.CLIENT_ORIGIN || '*'
const API_PREFIX = '/api/v1'

const supabaseUrl = process.env.SUPABASE_URL
const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY

const supabase = supabaseUrl && serviceRoleKey
  ? createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  })
  : null

const deadlineStatuses = ['Not Started', 'In Progress', 'Submitted', 'Overdue']
const userSelectableStatuses = ['Not Started', 'In Progress', 'Submitted']
const priorities = ['High', 'Medium', 'Low']
const reminderOffsets = [7, 3, 1, 0]

function isAllowedOrigin(origin) {
  if (!origin || CLIENT_ORIGIN === '*') return true
  const configuredOrigins = CLIENT_ORIGIN.split(',').map((item) => item.trim())
  return configuredOrigins.includes(origin)
}

app.use(cors({
  origin(origin, callback) {
    callback(null, isAllowedOrigin(origin))
  },
  credentials: true,
}))
app.use(express.json())

function ok(res, data, message = 'Success', status = 200, meta) {
  const body = { ok: true, data, message }
  if (meta) body.meta = meta
  return res.status(status).json(body)
}

function fail(res, status, code, message, details) {
  const error = { code, message }
  if (details?.length) error.details = details
  return res.status(status).json({ ok: false, error })
}

function asyncRoute(handler) {
  return (req, res, next) => Promise.resolve(handler(req, res, next)).catch(next)
}

function getBearerToken(req) {
  const header = req.get('authorization') || ''
  const [scheme, token] = header.split(' ')
  return scheme?.toLowerCase() === 'bearer' ? token : null
}

async function requireAuth(req, res, next) {
  if (!supabase) {
    return fail(res, 500, 'INTERNAL_SERVER_ERROR', 'Supabase server configuration is missing')
  }

  const token = getBearerToken(req)
  if (!token) {
    return fail(res, 401, 'UNAUTHORIZED', 'Missing bearer token')
  }

  const { data, error } = await supabase.auth.getUser(token)
  if (error || !data?.user) {
    return fail(res, 401, 'UNAUTHORIZED', 'Invalid or expired token')
  }

  req.user = data.user
  return next()
}

function cleanString(value) {
  if (typeof value !== 'string') return null
  const trimmed = value.trim()
  return trimmed.length ? trimmed : null
}

function isHttpUrl(value) {
  if (!value) return true
  try {
    const url = new URL(value)
    return url.protocol === 'http:' || url.protocol === 'https:'
  } catch {
    return false
  }
}

function pagination(req) {
  const page = Math.max(Number.parseInt(req.query.page || '1', 10), 1)
  const limit = Math.min(Math.max(Number.parseInt(req.query.limit || '20', 10), 1), 100)
  const from = (page - 1) * limit
  const to = from + limit - 1
  return { page, limit, from, to }
}

function pageMeta(page, limit, total = 0) {
  return {
    page,
    limit,
    total,
    total_pages: Math.ceil(total / limit),
  }
}

function validationError(res, details) {
  return fail(res, 400, 'VALIDATION_ERROR', 'Invalid input', details)
}

function deriveDeadlineStatus(deadline) {
  if (!deadline) return deadline
  if (deadline.status !== 'Submitted' && new Date(deadline.due_date).getTime() < Date.now()) {
    return { ...deadline, status: 'Overdue' }
  }
  return deadline
}

function normalizeDeadline(deadline) {
  return deriveDeadlineStatus(deadline)
}

async function findOwnedCourse(userId, courseId) {
  const { data, error } = await supabase
    .from('courses')
    .select('*')
    .eq('id', courseId)
    .eq('user_id', userId)
    .maybeSingle()

  if (error) throw error
  return data
}

async function findOwnedDeadline(userId, deadlineId) {
  const { data, error } = await supabase
    .from('deadlines')
    .select('*, course:courses(id, course_name, course_code)')
    .eq('id', deadlineId)
    .eq('user_id', userId)
    .maybeSingle()

  if (error) throw error
  return data ? normalizeDeadline(data) : null
}

function validateCourseInput(body, partial = false) {
  const details = []
  const courseName = cleanString(body.course_name)
  const courseCode = cleanString(body.course_code)
  const semester = cleanString(body.semester)

  if (!partial && !courseName) {
    details.push({ field: 'course_name', message: 'Course name is required' })
  }
  if (courseName && courseName.length > 120) {
    details.push({ field: 'course_name', message: 'Course name must be 120 characters or less' })
  }
  if (courseCode && courseCode.length > 50) {
    details.push({ field: 'course_code', message: 'Course code must be 50 characters or less' })
  }
  if (semester && semester.length > 50) {
    details.push({ field: 'semester', message: 'Semester must be 50 characters or less' })
  }

  const payload = {}
  if (courseName !== null) payload.course_name = courseName
  if ('course_code' in body) payload.course_code = courseCode
  if ('semester' in body) payload.semester = semester

  return { details, payload }
}

function validateDeadlineInput(body, partial = false) {
  const details = []
  const payload = {}

  if (!partial || 'course_id' in body) {
    if (!cleanString(body.course_id)) details.push({ field: 'course_id', message: 'Course is required' })
    else payload.course_id = cleanString(body.course_id)
  }

  if (!partial || 'title' in body) {
    const title = cleanString(body.title)
    if (!title) details.push({ field: 'title', message: 'Title is required' })
    else if (title.length > 160) details.push({ field: 'title', message: 'Title must be 160 characters or less' })
    else payload.title = title
  }

  if (!partial || 'due_date' in body) {
    const dueDate = cleanString(body.due_date)
    if (!dueDate || Number.isNaN(Date.parse(dueDate))) details.push({ field: 'due_date', message: 'A valid due date is required' })
    else payload.due_date = dueDate
  }

  if ('status' in body) {
    if (!userSelectableStatuses.includes(body.status)) details.push({ field: 'status', message: 'Status is invalid' })
    else payload.status = body.status
  } else if (!partial) {
    payload.status = 'Not Started'
  }

  if ('priority' in body) {
    if (!priorities.includes(body.priority)) details.push({ field: 'priority', message: 'Priority is invalid' })
    else payload.priority = body.priority
  } else if (!partial) {
    payload.priority = 'Medium'
  }

  if ('description' in body) {
    const description = typeof body.description === 'string' ? body.description.trim() : null
    if (description && description.length > 2000) details.push({ field: 'description', message: 'Description must be 2000 characters or less' })
    else payload.description = description
  }

  if ('submission_link' in body) {
    const submissionLink = cleanString(body.submission_link)
    if (submissionLink && !isHttpUrl(submissionLink)) details.push({ field: 'submission_link', message: 'Submission link must be an HTTP or HTTPS URL' })
    else payload.submission_link = submissionLink
  }

  return { details, payload }
}

app.get(`${API_PREFIX}/health`, (req, res) => {
  ok(res, {
    service: 'server',
    status: 'running',
    timestamp: new Date().toISOString(),
  }, 'UniDeadline Tracker API is running')
})

app.get(API_PREFIX, (req, res) => {
  ok(res, { name: 'UniDeadline Tracker API' }, 'Welcome to UniDeadline Tracker API')
})

app.get(`${API_PREFIX}/me`, requireAuth, asyncRoute(async (req, res) => {
  const { data: profile, error } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', req.user.id)
    .maybeSingle()

  if (error) throw error
  if (profile) return ok(res, profile, 'Current user loaded')

  const { data: created, error: insertError } = await supabase
    .from('profiles')
    .insert({
      id: req.user.id,
      email: req.user.email,
      display_name: req.user.user_metadata?.display_name || req.user.email?.split('@')[0] || null,
    })
    .select('*')
    .single()

  if (insertError) throw insertError
  return ok(res, created, 'Current user loaded')
}))

app.get(`${API_PREFIX}/courses`, requireAuth, asyncRoute(async (req, res) => {
  const { page, limit, from, to } = pagination(req)
  const sortOrder = req.query.sort_order === 'desc' ? 'desc' : 'asc'
  let query = supabase
    .from('courses')
    .select('*', { count: 'exact' })
    .eq('user_id', req.user.id)

  if (cleanString(req.query.q)) {
    const q = cleanString(req.query.q).replaceAll('%', '')
    query = query.or(`course_name.ilike.%${q}%,course_code.ilike.%${q}%`)
  }
  if (cleanString(req.query.semester)) {
    query = query.eq('semester', cleanString(req.query.semester))
  }

  const { data, error, count } = await query
    .order('course_name', { ascending: sortOrder === 'asc' })
    .range(from, to)

  if (error) throw error
  return ok(res, data || [], 'Courses loaded', 200, pageMeta(page, limit, count || 0))
}))

app.post(`${API_PREFIX}/courses`, requireAuth, asyncRoute(async (req, res) => {
  const { details, payload } = validateCourseInput(req.body)
  if (details.length) return validationError(res, details)

  const { data, error } = await supabase
    .from('courses')
    .insert({ ...payload, user_id: req.user.id })
    .select('*')
    .single()

  if (error?.code === '23505') return fail(res, 409, 'CONFLICT', 'Course already exists for this semester')
  if (error) throw error
  return ok(res, data, 'Course created', 201)
}))

app.patch(`${API_PREFIX}/courses/:id`, requireAuth, asyncRoute(async (req, res) => {
  const { details, payload } = validateCourseInput(req.body, true)
  if (details.length) return validationError(res, details)
  if (!Object.keys(payload).length) return validationError(res, [{ field: 'body', message: 'At least one field is required' }])

  const { data, error } = await supabase
    .from('courses')
    .update(payload)
    .eq('id', req.params.id)
    .eq('user_id', req.user.id)
    .select('*')
    .maybeSingle()

  if (error?.code === '23505') return fail(res, 409, 'CONFLICT', 'Course already exists for this semester')
  if (error) throw error
  if (!data) return fail(res, 404, 'NOT_FOUND', 'Course not found')
  return ok(res, data, 'Course updated')
}))

app.delete(`${API_PREFIX}/courses/:id`, requireAuth, asyncRoute(async (req, res) => {
  const course = await findOwnedCourse(req.user.id, req.params.id)
  if (!course) return fail(res, 404, 'NOT_FOUND', 'Course not found')

  const { count, error: countError } = await supabase
    .from('deadlines')
    .select('id', { count: 'exact', head: true })
    .eq('course_id', req.params.id)
    .eq('user_id', req.user.id)

  if (countError) throw countError
  if ((count || 0) > 0) {
    return fail(res, 409, 'COURSE_HAS_DEADLINES', 'Course cannot be deleted because it still has deadlines')
  }

  const { error } = await supabase
    .from('courses')
    .delete()
    .eq('id', req.params.id)
    .eq('user_id', req.user.id)

  if (error) throw error
  return ok(res, { id: req.params.id }, 'Course deleted')
}))

app.get(`${API_PREFIX}/deadlines`, requireAuth, asyncRoute(async (req, res) => {
  const { page, limit, from, to } = pagination(req)
  const allowedSorts = ['due_date', 'created_at', 'priority', 'status']
  const sortBy = allowedSorts.includes(req.query.sort_by) ? req.query.sort_by : 'due_date'
  const sortOrder = req.query.sort_order === 'desc' ? 'desc' : 'asc'

  let query = supabase
    .from('deadlines')
    .select('*, course:courses(id, course_name, course_code)', { count: 'exact' })
    .eq('user_id', req.user.id)

  if (cleanString(req.query.course_id)) query = query.eq('course_id', cleanString(req.query.course_id))
  if (deadlineStatuses.includes(req.query.status)) {
    if (req.query.status === 'Overdue') query = query.lt('due_date', new Date().toISOString()).neq('status', 'Submitted')
    else query = query.eq('status', req.query.status)
  }
  if (priorities.includes(req.query.priority)) query = query.eq('priority', req.query.priority)
  if (cleanString(req.query.from)) query = query.gte('due_date', cleanString(req.query.from))
  if (cleanString(req.query.to)) query = query.lte('due_date', cleanString(req.query.to))
  if (cleanString(req.query.q)) {
    const q = cleanString(req.query.q).replaceAll('%', '')
    query = query.or(`title.ilike.%${q}%,description.ilike.%${q}%`)
  }

  const { data, error, count } = await query
    .order(sortBy, { ascending: sortOrder === 'asc' })
    .range(from, to)

  if (error) throw error
  return ok(res, (data || []).map(normalizeDeadline), 'Deadlines loaded', 200, pageMeta(page, limit, count || 0))
}))

app.post(`${API_PREFIX}/deadlines`, requireAuth, asyncRoute(async (req, res) => {
  const { details, payload } = validateDeadlineInput(req.body)
  if (details.length) return validationError(res, details)

  const course = await findOwnedCourse(req.user.id, payload.course_id)
  if (!course) return fail(res, 404, 'NOT_FOUND', 'Course not found')

  const { data, error } = await supabase
    .from('deadlines')
    .insert({ ...payload, user_id: req.user.id })
    .select('*, course:courses(id, course_name, course_code)')
    .single()

  if (error) throw error
  return ok(res, normalizeDeadline(data), 'Deadline created', 201)
}))

app.get(`${API_PREFIX}/deadlines/:id`, requireAuth, asyncRoute(async (req, res) => {
  const deadline = await findOwnedDeadline(req.user.id, req.params.id)
  if (!deadline) return fail(res, 404, 'NOT_FOUND', 'Deadline not found')

  const { data: reminders, error } = await supabase
    .from('reminders')
    .select('*')
    .eq('deadline_id', req.params.id)
    .order('reminder_time', { ascending: true })

  if (error) throw error
  return ok(res, { ...deadline, reminders: reminders || [] }, 'Deadline loaded')
}))

app.patch(`${API_PREFIX}/deadlines/:id`, requireAuth, asyncRoute(async (req, res) => {
  const { details, payload } = validateDeadlineInput(req.body, true)
  if (details.length) return validationError(res, details)
  if (!Object.keys(payload).length) return validationError(res, [{ field: 'body', message: 'At least one field is required' }])

  const current = await findOwnedDeadline(req.user.id, req.params.id)
  if (!current) return fail(res, 404, 'NOT_FOUND', 'Deadline not found')

  if (payload.course_id) {
    const course = await findOwnedCourse(req.user.id, payload.course_id)
    if (!course) return fail(res, 404, 'NOT_FOUND', 'Course not found')
  }

  const { data, error } = await supabase
    .from('deadlines')
    .update(payload)
    .eq('id', req.params.id)
    .eq('user_id', req.user.id)
    .select('*, course:courses(id, course_name, course_code)')
    .single()

  if (error) throw error

  if (payload.status === 'Submitted') {
    const { error: deleteError } = await supabase
      .from('reminders')
      .delete()
      .eq('deadline_id', req.params.id)
      .eq('sent_status', 'pending')
    if (deleteError) throw deleteError
  }

  return ok(res, normalizeDeadline(data), 'Deadline updated')
}))

app.delete(`${API_PREFIX}/deadlines/:id`, requireAuth, asyncRoute(async (req, res) => {
  const deadline = await findOwnedDeadline(req.user.id, req.params.id)
  if (!deadline) return fail(res, 404, 'NOT_FOUND', 'Deadline not found')

  const { error } = await supabase
    .from('deadlines')
    .delete()
    .eq('id', req.params.id)
    .eq('user_id', req.user.id)

  if (error) throw error
  return ok(res, { id: req.params.id }, 'Deadline deleted')
}))

app.get(`${API_PREFIX}/dashboard/weekly`, requireAuth, asyncRoute(async (req, res) => {
  const weekStart = cleanString(req.query.week_start) || getCurrentMonday()
  if (!/^\d{4}-\d{2}-\d{2}$/.test(weekStart)) {
    return fail(res, 400, 'INVALID_QUERY', 'week_start must be YYYY-MM-DD')
  }

  const start = new Date(`${weekStart}T00:00:00+07:00`)
  const end = new Date(start)
  end.setDate(end.getDate() + 6)
  end.setHours(23, 59, 59, 999)

  const { data, error } = await supabase
    .from('deadlines')
    .select('*, course:courses(id, course_name, course_code)')
    .eq('user_id', req.user.id)
    .gte('due_date', start.toISOString())
    .lte('due_date', end.toISOString())
    .order('due_date', { ascending: true })

  if (error) throw error

  const deadlines = (data || []).map(normalizeDeadline)
  const summary = {
    total: deadlines.length,
    not_started: deadlines.filter((item) => item.status === 'Not Started').length,
    in_progress: deadlines.filter((item) => item.status === 'In Progress').length,
    submitted: deadlines.filter((item) => item.status === 'Submitted').length,
    overdue: deadlines.filter((item) => item.status === 'Overdue').length,
    high_priority: deadlines.filter((item) => item.priority === 'High').length,
  }

  const weekEnd = end.toISOString().slice(0, 10)
  return ok(res, { week_start: weekStart, week_end: weekEnd, summary, deadlines }, 'Weekly dashboard loaded')
}))

app.get(`${API_PREFIX}/reminders`, requireAuth, asyncRoute(async (req, res) => {
  const { page, limit, from, to } = pagination(req)
  const { data: ownedDeadlines, error: deadlineError } = await supabase
    .from('deadlines')
    .select('id')
    .eq('user_id', req.user.id)

  if (deadlineError) throw deadlineError
  const ids = (ownedDeadlines || []).map((item) => item.id)
  if (!ids.length) return ok(res, [], 'Reminders loaded', 200, pageMeta(page, limit, 0))

  let query = supabase
    .from('reminders')
    .select('*, deadline:deadlines(id, title, due_date)', { count: 'exact' })
    .in('deadline_id', ids)

  if (['pending', 'sent', 'failed'].includes(req.query.sent_status)) query = query.eq('sent_status', req.query.sent_status)
  if (cleanString(req.query.from)) query = query.gte('reminder_time', cleanString(req.query.from))
  if (cleanString(req.query.to)) query = query.lte('reminder_time', cleanString(req.query.to))

  const { data, error, count } = await query
    .order('reminder_time', { ascending: true })
    .range(from, to)

  if (error) throw error
  return ok(res, data || [], 'Reminders loaded', 200, pageMeta(page, limit, count || 0))
}))

app.patch(`${API_PREFIX}/deadlines/:id/reminder`, requireAuth, asyncRoute(async (req, res) => {
  const deadline = await findOwnedDeadline(req.user.id, req.params.id)
  if (!deadline) return fail(res, 404, 'NOT_FOUND', 'Deadline not found')

  if (typeof req.body.enabled !== 'boolean') {
    return validationError(res, [{ field: 'enabled', message: 'Enabled must be true or false' }])
  }

  const { error: deleteError } = await supabase
    .from('reminders')
    .delete()
    .eq('deadline_id', req.params.id)
    .eq('sent_status', 'pending')

  if (deleteError) throw deleteError
  if (!req.body.enabled || deadline.status === 'Submitted') {
    return ok(res, [], 'Reminder settings updated')
  }

  const offsets = Array.isArray(req.body.reminder_offsets) ? req.body.reminder_offsets : []
  const invalidOffsets = offsets.filter((offset) => !reminderOffsets.includes(offset))
  if (!offsets.length || invalidOffsets.length) {
    return validationError(res, [{ field: 'reminder_offsets', message: 'Reminder offsets must use 7, 3, 1, or 0' }])
  }

  const dueDate = new Date(deadline.due_date)
  const rows = [...new Set(offsets)].map((offset) => {
    const reminderTime = new Date(dueDate)
    reminderTime.setDate(reminderTime.getDate() - offset)
    return {
      deadline_id: req.params.id,
      reminder_time: reminderTime.toISOString(),
      channel: req.body.channel === 'email' ? 'email' : 'in_app',
      sent_status: 'pending',
    }
  })

  const { data, error } = await supabase
    .from('reminders')
    .insert(rows)
    .select('*')

  if (error) throw error
  return ok(res, data || [], 'Reminder settings updated')
}))

function getCurrentMonday() {
  const now = new Date()
  const day = now.getDay() || 7
  const monday = new Date(now)
  monday.setDate(now.getDate() - day + 1)
  return monday.toISOString().slice(0, 10)
}

app.use((req, res) => {
  fail(res, 404, 'NOT_FOUND', 'Endpoint not found')
})

app.use((error, req, res, next) => {
  console.error(error)
  fail(res, 500, 'INTERNAL_SERVER_ERROR', 'Unexpected server error')
})

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`)
})
