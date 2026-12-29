::  behavioral tests for the %seer agent.
::
::  each test drives the real agent with a fixed bowl. the runtime is
::  simulated by feeding the ship's own outbound request wires back
::  through on-arvo with iris responses and behn wakes.
::
::  run on a ship with the desk installed:
::    -test /=seer=/tests ~
::
/-  *seer, mcp
/+  *test, *seer, effects=seer-effects, net=seer-net, oa=seer-oauth, ev=seer-evidence, api=seer-mcp
/=  seer-agent  /app/seer
/=  index  /app/seer/index
/=  stream  /tests/seer-net
/=  tokens  /tests/seer-oauth
/*  tool-catalog  %txt  /tests/fixtures/tool-catalog/txt
|%
++  fixed-now  fixed-now:tokens
++  in-one-hour  in-one-hour:tokens
++  bol
  ^-  bowl:gall
  %*  .  *bowl:gall
    our  ~zod
    src  ~zod
    dap  %seer
    sap  /gall/hood
    now  fixed-now
    byk  [~zod %seer da+fixed-now]
  ==
::  +ag: fresh agent core under the fixed bowl
::
++  ag
  =/  core  ~(. seer-agent bol)
  +:on-init:core
::  +do: apply one %seer-action poke, keeping only the next core
::
++  do
  |=  [core=agent:gall act=action]
  ^-  agent:gall
  (do-command core (command-for core act))
::  +run: apply one %seer-action poke, keeping the cards it emits
::
++  run
  |=  [core=agent:gall act=action]
  ^-  [(list card:agent:gall) agent:gall]
  (on-poke:core %seer-action !>((command-for core act)))
::  +do-noun: apply one %noun poke (dojo-style commands)
::
++  do-noun
  |=  [core=agent:gall a=*]
  ^-  agent:gall
  +:(on-poke:core %noun !>(a))
++  wake
  ^-  sign-arvo
  [%behn %wake ~]
++  finished
  |=  [status=@ud headers=header-list:http body=@t]
  ^-  sign-arvo
  [%iris %http-response %finished [status headers] `['text/plain' (as-octs:mimes:html body)]]
++  progress
  |=  bytes=@ud
  ^-  sign-arvo
  [%iris %http-response %progress [200 ~] bytes ~ ~]
++  cancelled
  ^-  sign-arvo
  [%iris %http-response %cancel ~]
::  +command-for: .act as a command whose operation id is its own for
::  this state and action. the id reads the saved state's value: its
::  type is the same every time, and serializing it took nine tenths of
::  the suite's run
::
++  command-for
  |=  [core=agent:gall act=action]
  ^-  command
  (make-command (slav %da (peek-epoch core)) (scot %uv (shax (jam [q:on-save:core act]))) act)
++  do-command
  |=  [core=agent:gall cmd=command]
  ^-  agent:gall
  +:(on-poke:core %seer-action !>(cmd))
++  peek-noun
  |=  [core=agent:gall =path]
  ^-  *
  =/  res  (on-peek:core path)
  ?>  ?=([~ ~ *] res)
  q.q.u.u.res
++  peek-receipt
  |=  [core=agent:gall cmd=command]
  ^-  json
  =/  query  [epoch.cmd operation.cmd `digest.cmd]
  (need ((soft json) (peek-noun core /x/operation-result/[(scot %uv (jam query))])))
::  +fixture-model: the profile a catalog of one model named 'test' yields
::
++  fixture-model
  ^-  assistant-model
  %*  .  *assistant-model
    id        %codex-test
    provider  %codex
    role      %default
    selector  'openai-codex/test'
    model     'test'
    label     'Test'
    origin    'catalog'
  ==
++  peek-logins
  |=  core=agent:gall
  ^-  (map @tas login-request)
  (need ((soft ,(map @tas login-request)) (peek-noun core /x/logins)))
++  peek-accounts
  |=  core=agent:gall
  ^-  (map ai-provider account-view)
  (need ((soft ,(map ai-provider account-view)) (peek-noun core /x/accounts)))
++  peek-stack
  |=  [core=agent:gall name=@tas]
  ^-  (unit stack)
  (need ((soft ,(unit stack)) (peek-noun core /x/stacks/[name])))
++  peek-ai
  |=  core=agent:gall
  ^-  ai-state
  (need ((soft ai-state) (peek-noun core /x/ai-state)))
++  peek-version
  |=  [core=agent:gall kind=entity-kind who=@p scope=@tas id=@tas]
  ^-  (unit entity-version)
  =/  value  (peek-noun core /x/entity-version/[kind]/[(scot %p who)]/[scope]/[id])
  (need ((soft ,(unit entity-version)) value))
++  peek-work
  |=  [core=agent:gall kind=entity-kind scope=@tas id=@tas]
  ^-  (unit work-record)
  (need ((soft ,(unit work-record)) (peek-noun core /x/work/[kind]/~zod/[scope]/[id])))
++  peek-context
  |=  core=agent:gall
  ^-  json
  (need ((soft json) (peek-noun core /x/agent-context)))
++  peek-epoch
  |=  core=agent:gall
  ^-  @t
  (json-text (peek-context core) 'idempotency_epoch')
++  peek-read
  |=  [core=agent:gall query=agent-read]
  ^-  json
  (need ((soft json) (peek-noun core /x/agent-read/[(scot %uv (jam query))])))
++  peek-packet
  |=  [core=agent:gall id=@ux]
  ^-  json
  (need ((soft json) (peek-noun core /x/context-packet/[(scot %ux id)]/[(scot %ud 262.144)])))
++  peek-snapshot
  |=  [core=agent:gall id=@ux bytes=@ud]
  ^-  json
  =/  value  (peek-noun core /x/evidence-snapshot/[(scot %ux id)]/0/[(scot %ud bytes)]/[(scot %ud 65.536)])
  (need ((soft json) value))
++  at-time
  |=  [core=agent:gall now=@da]
  ^-  agent:gall
  (agent-via core %*(. bol now now))
::  +when: the same agent at time .now, as a timer's wake finds it: no
::  reload, so nothing overdue is settled first
::
++  when
  |=  [core=agent:gall now=@da]
  ^-  agent:gall
  ~(. core %*(. bol now now))
++  take-clay
  |=  [core=agent:gall id=@tas generation=@ud content=@t]
  ^-  agent:gall
  =.  core  (agent-via core %*(. bol src ~nec))
  =/  acquired=acquired-context  [content %full ~]
  =.  core
    +:(on-agent:core [%shared-fetch id (scot %ud generation) ~] [%fact %noun !>([%1 'Clay fixture' %txt acquired])])
  +:(on-load:ag on-save:core)
++  read-query
  ^-  agent-read
  %*  .  *agent-read
    kind        %orientation
    projection  %metadata
    limit       20
    max-bytes   32.768
  ==
++  json-field
  |=  [value=json key=@t]
  ^-  json
  ?>  ?=(%o -.value)
  (~(got by p.value) key)
++  json-text
  |=  [value=json key=@t]
  ^-  @t
  =/  field  (json-field value key)
  ?>  ?=(%s -.field)
  p.field
++  json-rows
  |=  [value=json key=@t]
  ^-  (list json)
  =/  field  (json-field value key)
  ?>  ?=(%a -.field)
  p.field
::
::  the ship's outbound cards
::
++  requests
  |=  cards=(list card:agent:gall)
  ^-  (list [wire=path req=request:http])
  %+  murn  cards
  |=  c=card:agent:gall
  ^-  (unit [wire=path req=request:http])
  =/  hit  ((soft ,[%pass wire=path %arvo %i %request req=request:http *]) c)
  ?~  hit  ~
  `[wire.u.hit req.u.hit]
++  waits
  |=  cards=(list card:agent:gall)
  ^-  (list [wire=path at=@da])
  %+  murn  cards
  |=  c=card:agent:gall
  ^-  (unit [wire=path at=@da])
  =/  hit  ((soft ,[%pass wire=path %arvo %b %wait at=@da]) c)
  ?~  hit  ~
  `[wire.u.hit at.u.hit]
::  +passes: outgoing requests, without replies to watchers
::
++  passes
  |=  cards=(list card:agent:gall)
  ^-  (list card:agent:gall)
  (skim cards |=(c=card:agent:gall ?=([%pass *] c)))
++  snapshot-text
  |=  [core=agent:gall id=@ux]
  ^-  tape
  =/  record  (~(got by snapshots.evidence:(peek-ai core)) id)
  (trip (json-text (peek-snapshot core id bytes.record) 'text'))
++  cancels
  |=  cards=(list card:agent:gall)
  ^-  (list path)
  %+  murn  cards
  |=  c=card:agent:gall
  ^-  (unit path)
  =/  hit  ((soft ,[%pass wire=path %arvo %i %cancel-request ~]) c)
  ?~  hit  ~
  `wire.u.hit
++  request-on
  |=  [cards=(list card:agent:gall) =wire]
  ^-  (unit request:http)
  =/  rows  (skim (requests cards) |=([w=path *] =(w wire)))
  ?~  rows  ~
  `req.i.rows
++  wait-on
  |=  [cards=(list card:agent:gall) =wire]
  ^-  (unit @da)
  =/  rows  (skim (waits cards) |=([w=path *] =(w wire)))
  ?~  rows  ~
  `at.i.rows
++  cancel-on
  |=  [cards=(list card:agent:gall) =wire]
  ^-  ?
  ?=(^ (skim (cancels cards) |=(w=path =(w wire))))
++  wire-headed
  |=  [cards=(list card:agent:gall) head=@tas]
  ^-  (unit path)
  =/  rows  (skim (requests cards) |=([w=path *] ?&(?=(^ w) =(head i.w))))
  ?~  rows  ~
  `wire.i.rows
++  request-wire
  |=  [core=agent:gall kind=entity-kind id=@tas attempt=@ud]
  ^-  wire
  =/  token  (dispatch-token operating:(saved core) [kind ~zod %root id] attempt)
  /seer-request/[kind]/[id]/(scot %ud attempt)/(scot %ux token)
++  deadline-wire
  |=  [core=agent:gall kind=entity-kind id=@tas attempt=@ud]
  ^-  wire
  [%seer-deadline (slag 1 (request-wire core kind id attempt))]
++  login-deadline-wire
  |=  [id=@tas attempt=@ud]
  ^-  wire
  /seer-deadline/login/[id]/(scot %ud attempt)
++  login-wire
  |=  [id=@tas step=@tas attempt=@ud]
  ^-  wire
  /seer-login/[id]/[step]/(scot %ud attempt)
++  poll-wire
  |=  [id=@tas attempt=@ud]
  ^-  wire
  /seer-poll/[id]/(scot %ud attempt)
++  body-json
  |=  req=request:http
  ^-  json
  ?~  body.req  ~
  (fall (decode:net q.u.body.req) ~)
::
::  provider fixtures
::
++  catalog-body
  |=  [slug=@t label=@t]
  ^-  @t
  (en:json:html (pairs:enjs:format ~[['data' a+~[(pairs:enjs:format ~[['id' s+slug] ['display_name' s+label]])]]]))
++  codex-stream
  |=  [text=@t input=@ud output=@ud]
  ^-  @t
  (sse:stream ~[(message-item:stream ~[text]) (completed-event:stream input output)])
++  codex-answer
  |=  [answer=@t input=@ud output=@ud]
  ^-  @t
  =/  text  (en:json:html (pairs:enjs:format ~[['answer' s+answer] ['citations' a+~]]))
  (codex-stream text input output)
++  codex-token-body
  ^-  @t
  %-  en:json:html
  %-  pairs:enjs:format
  :~  ['access_token' s+account-jwt:tokens]
      ['refresh_token' s+'codex-refresh-1']
      ['id_token' s+id-jwt:tokens]
      ['token_type' s+'Bearer']
  ==
++  claude-token-body
  ^-  @t
  %-  en:json:html
  %-  pairs:enjs:format
  :~  ['access_token' s+'sk-ant-oat01-access']
      ['refresh_token' s+'sk-ant-ort01-refresh']
      ['expires_in' (numb:enjs:format 3.600)]
      ['account' (pairs:enjs:format ~[['uuid' s+'user-1'] ['email_address' s+'person@example.com']])]
      ['scope' s+'user:inference']
  ==
::  +connect: sign a provider in with an api key, then answer the catalog
::  request the ship sends so one model named 'test' is registered.
::
++  connect
  |=  [core=agent:gall provider=ai-provider]
  ^-  agent:gall
  =/  key  ?:(=(%codex provider) 'sk-test-codex-key' 'sk-ant-api03-test-key')
  =^  cards  core  (run core [%import-account provider %api-key key '' '' ~ ''])
  =/  catalog  (need (wire-headed cards %seer-catalog))
  +:(on-arvo:core catalog (finished 200 ~ (catalog-body 'test' 'Test')))
++  deck-with-cards
  |=  [title=@t names=(list @tas)]
  ^-  agent:gall
  =/  core  (do ag [%new-stack %s1 title ~])
  |-
  ?~  names  core
  %=  $
    names  t.names
    core   (do core [%new-item ~zod ~zod %s1 i.names 'Card' *perm-config 'front' 'back'])
  ==
::  +connected-question: a stack with one card, a codex account, and
::  question q1 dispatched at attempt 1
::
++  connected-question
  ^-  [cards=(list card:agent:gall) core=agent:gall]
  =/  core  (deck-with-cards 'Stack' ~[%c1])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  (run core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
::  +web-source: attach one web source under stack s1 and keep the cards
::
++  web-source
  |=  [core=agent:gall id=@tas url=@t]
  ^-  [cards=(list card:agent:gall) core=agent:gall]
  (run core [%add-context-source id [%stack ~zod %s1 ~] %web 'Web' url ''])
::
::  Bare and tagged %0 saves predate the revlog, not contexts or receipts.
::
++  test-on-load-migrates-pre-revlog-state
  ^-  tang
  =/  note
    |=  [c=agent:gall id=@tas]
    (do c [%add-context-source id [%stack ~zod %s1 ~] %note 'Note' '' id])
  =/  core  (deck-with-cards 'Stack one' ~[%c1])
  =/  before  (saved (note core %first))
  =/  old=seer-state-0
    %*  .  *seer-state-0
      stacks         stacks.before
      contexts       contexts.before
      context-count  context-count.before
      evidence       evidence.before
      learning       learning.before
      operating      operating.before
    ==
  =/  check
    |=  snapshot=*
    =/  loaded  +:(on-load:ag !>(snapshot))
    =/  log  (need ((soft (list (pair @ud review-event))) (peek-noun loaded /x/revlog)))
    =/  next  (saved (note (at-time loaded in-one-hour) %second))
    ;:  weld
      (expect-eq !>(`(list (pair @ud review-event))`~) !>(log))
      (expect-eq !>([2 4]) !>([context-count receipt-count.operating]:next))
      (expect-eq !>(before) !>((saved loaded)))
    ==
  (weld (check old) (check [%0 old]))
::
::  on-load: a [%1 ...] save keeps its stacks and starts with rwkv off.
::
++  test-on-load-upgrades-v1-state
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack one' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c1 'One' *perm-config 'front' 'back'])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c2 'Two' *perm-config 'front' 'back'])
  =.  core  (do core [%answered-item ~zod %s1 %c1 %good])
  =.  core  (do core [%answered-item ~zod %s1 %c2 %easy])
  ::  Show c1 again before the upgrade, then answer it an hour later.
  =.  core  (do core [%raise-item ~zod %s1 %c1])
  =/  before  (saved +:(show core))
  =/  old  (legacy-review-save before operating.before)
  =/  later  (when ag in-one-hour)
  =/  expected=(list (pair @ud review-event))
    :~  [0 [0 (card-in %c1) %good %learn fixed-now fixed-now %s1 %default]]
        [1 [1 (card-in %c2) %easy %learn fixed-now fixed-now %s1 %default]]
        [2 [2 (card-in %c1) %good %review fixed-now in-one-hour %s1 %default]]
    ==
  =/  check
    |=  snapshot=*
    =/  loaded  +:(on-load:later !>(snapshot))
    =/  restored  (saved loaded)
    =/  cfg  (peek-rwkv loaded)
    =/  graded  (do loaded [%answered-item ~zod %s1 %c1 %good])
    =/  after  (saved graded)
    =/  item  (~(got by items:(need (peek-stack graded %s1))) %c1)
    ;:  weld
      (expect-eq !>((~(got by stacks.before) %s1)) !>((need (peek-stack loaded %s1))))
      (expect-eq !>(b+%.n) !>((json-field cfg 'enabled')))
      (expect-eq !>(n+'900000') !>((json-field cfg 'target_ppm')))
      (expect-eq !>(n+'200') !>((json-field cfg 'max_daily')))
      (expect-eq !>([rwkv-default ~]) !>([rwkv predictions]:restored))
      (expect-eq !>(learning.before) !>(learning.restored))
      (expect-eq !>(`(list @ud)`~[0 1 2]) !>((rwkv-ids graded)))
      (expect-eq !>(expected) !>((tap:revlog-on review-log.after)))
      (expect-eq !>([3 3]) !>([next-review-id observation-count.learning]:after))
      (expect-eq !>(~) !>(pending-show.after))
      (expect-eq !>([2 ~d1]) !>([box interval]:learn.item))
    ==
  (weld (check old) (check [%1 old]))
::
::  Freeze the common field order of bare 1, tagged 1 and both %2 saves.
::  Only %2 put the config and predictions before the operating record.
::
++  legacy-review-save
  |=  [cur=seer-state tail=*]
  ^-  *
  :*  stacks.cur  paths.cur  stack-subs.cur  captures.cur
      provenance.cur  questions.cur  models.cur  changes.cur
      logins.cur  accounts.cur  catalog-pending.cur  catalog-active.cur
      catalog-serial.cur  contexts.cur  context-count.cur  evidence.cur
      learning.cur  shared-context.cur  shared-manifest-rev.cur
      outstanding-keens.cur  remote-manifests.cur  recent-clay.cur
      context-revs.cur  review-log.cur  next-review-id.cur
      pending-show.cur  tail
  ==
::
::  The batch changed shape before the tag did. Keep it a noun.
::
++  save-v2
  |=  [cur=seer-state batch=*]
  ^-  *
  [%2 (legacy-review-save cur [rwkv.cur batch operating.cur])]
::
++  test-on-load-unpinned-v2
  ^-  tang
  =/  ready  (finish-card-plan pending-card-plan %c1)
  =/  core  (do ready [%set-rwkv-config (rwkv-on 200)])
  =/  cur  (saved +:(show core))
  =/  scores  (my ~[[(card-in %c3) .~0.99]])
  =/  snapshot  (save-v2 cur [~ 0 fixed-now scores])
  =/  result  (mule |.((on-load:ag !>(snapshot))))
  ?:  ?=(%| -.result)  [leaf+"rejected the early %2 save" p.result]
  =/  loaded  +.p.result
  =/  after  (saved loaded)
  =/  again  (on-load:ag on-save:loaded)
  =/  bad  (mule |.((on-load:ag !>((save-v2 cur [~ 0 fixed-now 42])))))
  =/  unknown  (mule |.((on-load:ag !>([%5 cur]))))
  ;:  weld
    (expect-eq !>(%ready) !>(status:(~(got by changes.cur) %plan)))
    (expect-eq !>(`(list @da)`~[fixed-now]) !>(~(val by pending-show.after)))
    (expect-eq !>(cur) !>(after))
    (expect-eq !>(cur) !>((saved +.again)))
    (expect-eq !>((peek-queue core)) !>((peek-queue loaded)))
    (expect-eq !>((passes -:on-init:ag)) !>((passes -.p.result)))
    (expect-eq !>((passes -:on-init:ag)) !>((passes -.again)))
    (expect-eq !>(%.y) !>(?=(%| -.bad)))
    (expect-eq !>(%.y) !>(?=(%| -.unknown)))
  ==
::
::  on-load: a [%2 ...] save keeps every field it holds, the operating
::  record included, and starts with an empty rwkv store. the save is a
::  bare noun laid out as the base desk saved it, in the field order of
::  its seer-state, so no head mold shapes it; its operating record
::  carries the receipts of the pokes that built it and counters a fresh
::  agent-state does not have
::
++  test-on-load-upgrades-v2-state
  ^-  tang
  =/  core  (do rwkv-deck [%set-rwkv-config (rwkv-on 200)])
  =.  core  (do core (predict (head-of core) ~[[%c1 .~0.1]]))
  =/  cur  (saved +:(show core))
  ::  distinct values in the @ud fields, so a swap between them shows
  =.  cur  cur(catalog-serial 11, context-count 12, shared-manifest-rev 13)
  =.  operating.cur  operating.cur(revision 21, catalog-revision 22, next-incarnation 23)
  =/  restored  (on-load:ag !>((save-v2 cur predictions.cur)))
  =/  after  (saved +.restored)
  ;:  weld
    (expect-eq !>(%.y) !>(?=(^ predictions.cur)))
    %+  expect-eq
      !>(~[[/rwkv-expiry/(scot %da fixed-now) (add fixed-now rwkv-max-age)]])
    !>((waits -.restored))
    (expect-eq !>(%.y) !>(?=(^ review-log.cur)))
    (expect-eq !>(%.y) !>(?=(^ receipts.operating.cur)))
    (expect-eq !>(`fixed-now) !>((~(get by pending-show.after) (card-in %c1))))
    (expect-eq !>(cur(rwkv-blobs ~)) !>(after))
  ==
::
::  Start with an ordinary library command, not a hand-built save.
::
++  navigation
  ^-  agent:gall
  =/  core  (do ag [%new-stack %s1 'Coastal navigation' ~])
  (do core [%new-item ~zod ~zod %s1 %c1 'Port' *perm-config 'Which side is port?' 'Left when facing forward.'])
::
++  test-reload-resumes-study
  ^-  tang
  =/  core  (do navigation [%new-item ~zod ~zod %s1 %c2 'Starboard' *perm-config 'Which side is starboard?' 'Right when facing forward.'])
  =/  grade  (command-for core [%answered-item ~zod %s1 %c1 %easy])
  =/  studied  (do-command core grade)
  =/  receipt  (peek-receipt studied grade)
  =/  loaded  (at-time studied in-one-hour)
  =/  retried  (do-command loaded grade)
  =/  different  (make-command epoch.grade operation.grade [%answered-item ~zod %s1 %c2 %hard])
  =/  refused  (do-command retried different)
  =/  resumed  (at-time refused in-one-hour)
  =/  next  (do resumed [%answered-item ~zod %s1 %c2 %good])
  ;:  weld
    (expect-eq !>('committed') !>((json-text receipt 'effect')))
    (expect-eq !>(receipt) !>((peek-receipt loaded grade)))
    (expect-eq !>(~[0]) !>((rwkv-ids loaded)))
    (expect-eq !>('operation-digest-conflict') !>((json-text (peek-receipt refused different) 'reason')))
    (expect-eq !>(receipt) !>((peek-receipt resumed grade)))
    (expect-eq !>((peek-stack studied %s1)) !>((peek-stack resumed %s1)))
    (expect-eq !>(~[(card-in %c2)]) !>((peek-queue resumed)))
    (expect-eq !>(~[0 1]) !>((rwkv-ids next)))
    (expect-eq !>(`(list review)`~) !>((peek-queue next)))
  ==
::
::  rwkv artifact store over eyre
::
::  +eyre-bowl: the bowl gall gives a deal eyre makes for request
::  .eyre-id as identity .who. eyre deals as this ship only for an
::  authenticated session; gall keeps the provenance /eyre only for a
::  deal from this ship and leaves it empty for any other source. eyre
::  watches for the response before it pokes, and gall records that
::  watch in .sup under the duct eyre opened
::
++  eyre-bowl
  |=  [who=ship eyre-id=@ta]
  ^-  bowl:gall
  =/  base=bowl:gall  bol
  =/  from=path  ?:(=(our.base who) /eyre ~)
  %*  .  base
    src  who
    sap  from
    sup  (~(put by *bitt:gall) ~[/eyre/watch-response/[eyre-id]] who /http-response/[eyre-id])
  ==
::  +guest-id: the identity eyre gives a request with no session: the
::  low bytes of our scrambled name under 128 random bits, never ours
::
++  guest-id
  ^-  ship
  (end 3^16 (cat 3 (end 3^8 (fein:ob ~zod)) (~(raw og 0v1) 128)))
::
::  +exchange: one request as eyre pokes it, from .who, authenticated or
::  not; the response eyre would send, every card, and the next core
::
++  exchange
  |=  [core=agent:gall who=[src=ship authed=?] request=request:http]
  (exchange-with-toil 0 core who request)
::
::  The fixture bowl's ~zod and fixed time must never reach the host's
::  Gall namespace. Run the same poke as the browser, without a reload.
++  browser-poke
  |=  [version=@ud core=agent:gall id=@ta request=inbound-request:eyre]
  ^-  [(list card:agent:gall) agent:gall]
  (with-toil version |.((on-poke:core %handle-http-request !>([id request]))))
::
++  exchange-with-toil
  |=  $:  version=@ud
          core=agent:gall
          who=[src=ship authed=?]
          [method=method:http url=@t headers=header-list:http body=(unit octs)]
      ==
  ^-  [res=simple-payload:http cards=(list card:agent:gall) core=agent:gall]
  =/  request=inbound-request:eyre
    %*(. *inbound-request:eyre authenticated authed.who, request [method url headers body])
  (exchange-in version (agent-via core (eyre-bowl src.who 'blob')) request)
::
++  exchange-in
  |=  [version=@ud agent=agent:gall request=inbound-request:eyre]
  ^-  [res=simple-payload:http cards=(list card:agent:gall) core=agent:gall]
  =/  res  (browser-poke version agent 'blob' request)
  =/  facts=(list cage)
    %+  murn  -.res
    |=  =card:agent:gall
    ?.  ?=([%give %fact [[%http-response %blob ~] ~] *] card)  ~
    `cage.p.card
  ?>  ?=([[%http-response-header *] [%http-response-data *] ~] facts)
  :+  [!<(response-header:http q.i.facts) !<((unit octs) q.i.t.facts)]
    -.res
  +.res
::  +send: +exchange without the cards
::
++  send
  |=  $:  core=agent:gall
          who=[src=ship authed=?]
          request=[method=method:http url=@t headers=header-list:http body=(unit octs)]
      ==
  ^-  [simple-payload:http agent:gall]
  =/  sent  (exchange core who request)
  [res.sent core.sent]
++  owner     [~zod %.y]
++  guest     [guest-id %.n]
::  another ship signed in through eauth: eyre deals as that ship
++  stranger  [~nec %.n]
::  another ship's deal flagged authenticated: only a deal from this
::  ship is the owner's, whatever the request claims
++  forged    [~nec %.y]
++  sha-hex
  |=  data=octs
  ^-  @t
  (crip ((x-co:co 64) (rev 3 32 (shay data))))
++  blob-url
  |=  data=octs
  ^-  @t
  (cat 3 '/apps/seer/rwkv/' (sha-hex data))
++  put-blob
  |=  [core=agent:gall who=[ship ?] url=@t type=@t data=octs]
  (send core who %'PUT' url ~[['content-type' type]] `data)
++  get-blob
  |=  [core=agent:gall who=[ship ?] url=@t]
  (send core who %'GET' url ~ ~)
++  status
  |=(res=simple-payload:http status-code.response-header.res)
++  engine-octs  (as-octs:mimes:html 'engine bytes')
::  known answers, from a sha-256 computed outside hoon: of the 12 bytes
::  'engine bytes', and of the 8-byte wasm header 00 61 73 6d 01 00 00 00,
::  whose last three bytes are zero and so absent from its atom
::
++  engine-url
  '/apps/seer/rwkv/c66243794e2df3a6f1aa3845aebf84fd38b0fb66c12525c5768727237bab22d0'
++  wasm-head
  ^-  octs
  [8 0x1.6d73.6100]
++  wasm-head-url
  '/apps/seer/rwkv/93a44bbb96c751218e4c00d479e4c14358122a389acca16205b1e4d0dc5f9476'
::
::  an upload is stored only under the sha-256 of its own bytes, and only
::  with an allowed content-type; the same bytes again change nothing
::
++  test-rwkv-blob-upload-checks-hash
  ^-  tang
  =/  other=octs  (as-octs:mimes:html 'other bytes')
  =/  url  engine-url
  =/  core  ag
  =^  mismatch  core  (put-blob core owner url 'application/wasm' other)
  =^  untyped   core  (put-blob core owner url 'text/html' engine-octs)
  =^  missing   core  (get-blob core owner url)
  =^  stray     core  (get-blob core owner (blob-url other))
  =^  stored    core  (put-blob core owner url 'application/wasm' engine-octs)
  =^  again     core  (put-blob core owner url 'application/octet-stream' engine-octs)
  =^  served    core  (get-blob core owner url)
  ;:  weld
    (expect-eq !>(400) !>((status mismatch)))
    (expect-eq !>(415) !>((status untyped)))
    (expect-eq !>(404) !>((status missing)))
    (expect-eq !>(404) !>((status stray)))
    (expect-eq !>(201) !>((status stored)))
    (expect-eq !>(204) !>((status again)))
    (expect-eq !>(`(unit octs)``engine-octs) !>(data.served))
    %+  expect-eq  !>(`(unit @t)``'application/wasm')
    !>((get-header:http 'content-type' headers.response-header.served))
  ==
::
::  bytes are hashed at their full length: a body ending in zero bytes is
::  stored under the hash of all its bytes, not of its atom, and the same
::  atom at a shorter length does not match that path
::
++  test-rwkv-blob-hash-counts-trailing-zeros
  ^-  tang
  =/  head=octs   wasm-head
  =/  short=octs  [5 q.head]
  =/  core  ag
  =^  truncated  core  (put-blob core owner wasm-head-url 'application/wasm' short)
  =^  stored     core  (put-blob core owner wasm-head-url 'application/wasm' wasm-head)
  =^  served     core  (get-blob core owner wasm-head-url)
  ;:  weld
    (expect-eq !>(400) !>((status truncated)))
    (expect-eq !>(201) !>((status stored)))
    (expect-eq !>(`(unit octs)``wasm-head) !>(data.served))
  ==
::
::  a present blob is served with its bytes, its content-type, and
::  immutable caching keyed to the session cookie; an absent one is 404
::
++  test-rwkv-blob-get-serves-immutable
  ^-  tang
  =/  url  (blob-url engine-octs)
  =/  core  ag
  =^  absent  core  (get-blob core owner url)
  =^  stored  core  (put-blob core owner url 'application/wasm' engine-octs)
  =^  served  core  (get-blob core owner url)
  ;:  weld
    (expect-eq !>(`simple-payload:http`[[404 ~] ~]) !>(absent))
    %+  expect-eq
      !>  ^-  simple-payload:http
          :_  `engine-octs
          :-  200
          :~  ['content-type' 'application/wasm']
              ['cache-control' 'private, max-age=31536000, immutable']
              ['vary' 'Cookie']
          ==
    !>(served)
  ==
::
::  only the owner reads or writes the store: a guest or another ship
::  gets 403 and no bytes, present or not, and never the login redirect
::  the pages give
::
++  test-rwkv-blob-owner-only
  ^-  tang
  =/  url  (blob-url engine-octs)
  =/  core  ag
  =^  guest-put     core  (put-blob core guest url 'application/wasm' engine-octs)
  =^  stranger-put  core  (put-blob core stranger url 'application/wasm' engine-octs)
  =^  forged-put    core  (put-blob core forged url 'application/wasm' engine-octs)
  =^  unwritten     core  (get-blob core owner url)
  =^  guest-absent  core  (get-blob core guest url)
  =^  owner-put     core  (put-blob core owner url 'application/wasm' engine-octs)
  =^  guest-get     core  (get-blob core guest url)
  =^  stranger-get  core  (get-blob core stranger url)
  =^  forged-get    core  (get-blob core forged url)
  =^  owner-get     core  (get-blob core owner url)
  =^  page          core  (get-blob core guest '/apps/seer/review')
  ;:  weld
    (expect-eq !>([[403 ~] ~]) !>(guest-put))
    (expect-eq !>([[403 ~] ~]) !>(stranger-put))
    (expect-eq !>([[403 ~] ~]) !>(forged-put))
    (expect-eq !>(404) !>((status unwritten)))
    (expect-eq !>([[403 ~] ~]) !>(guest-absent))
    (expect-eq !>(201) !>((status owner-put)))
    (expect-eq !>([[403 ~] ~]) !>(guest-get))
    (expect-eq !>([[403 ~] ~]) !>(stranger-get))
    (expect-eq !>([[403 ~] ~]) !>(forged-get))
    (expect-eq !>(`(unit octs)``engine-octs) !>(data.owner-get))
    (expect-eq !>(307) !>((status page)))
  ==
::
++  test-rwkv-store-inventory
  ^-  tang
  =/  url  '/apps/seer/rwkv'
  =/  core  +:(put-blob ag owner wasm-head-url 'application/wasm' wasm-head)
  =^  guest-get   core  (get-blob core guest url)
  =^  forged-get  core  (get-blob core forged url)
  =^  res         core  (get-blob core owner url)
  =/  expected
    %-  pairs:enjs:format
    :~  ['used' (numb:enjs:format 8)]
        ['cap' (numb:enjs:format rwkv-store-cap)]
        ['remaining' (numb:enjs:format (sub rwkv-store-cap 8))]
        ['blobs' [%a ~[s+(sha-hex wasm-head)]]]
    ==
  ;:  weld
    (expect-eq !>([[403 ~] ~]) !>(guest-get))
    (expect-eq !>([[403 ~] ~]) !>(forged-get))
    (expect-eq !>(200) !>((status res)))
    (expect-eq !>(expected) !>((need (de:json:html q:(need data.res)))))
  ==
::
++  test-rwkv-cleanup
  ^-  tang
  =/  url  '/apps/seer/rwkv/unreferenced'
  =/  add-blob
    |=  [core=agent:gall type=@t data=octs]
    ^-  agent:gall
    +:(put-blob core owner (blob-url data) type data)
  =/  source  (as-octs:mimes:html 'source')
  =/  weights  (as-octs:mimes:html 'weights')
  =/  abandoned  (as-octs:mimes:html 'abandoned')
  =/  manifest
    |=  [engine=octs legacy=?]
    ^-  octs
    =/  entry  |=(data=octs (pairs:enjs:format ~[['sha256' s+(sha-hex data)]]))
    =/  binaries  ~[['engine' (entry engine)] ['weights' (entry weights)]]
    =/  names=(list @t)
      ~['LICENSE' 'NOTICE' 'THIRD-PARTY-LICENSES' 'rwkv-engine-source.tar' 'WEIGHTS-NOTICE.md']
    =/  files  (pairs:enjs:format (turn names |=(name=@t [name s+(sha-hex source)])))
    %-  as-octs:mimes:html
    %-  en:json:html
    (pairs:enjs:format ?:(legacy binaries [['files' files] binaries]))
  =/  current  (manifest engine-octs %.n)
  =/  rollback  (manifest wasm-head %.n)
  =/  cfg  rwkv-default
  =.  cfg  cfg(artifact-hash `(rev 3 32 (shay current)), artifact-url `(blob-url current))
  =/  core  (do ag [%set-rwkv-config cfg])
  =/  missing  (add-blob core 'application/x-tar' abandoned)
  ::  The pin protects the configured manifest even with a different MIME type.
  =.  core  (add-blob core 'application/octet-stream' current)
  =.  core  (add-blob core 'application/json' rollback)
  =.  core  (add-blob core 'application/wasm' engine-octs)
  =.  core  (add-blob core 'application/wasm' wasm-head)
  =.  core  (add-blob core 'application/octet-stream' weights)
  =.  core  (add-blob core 'application/x-tar' source)
  =/  protected  rwkv-blobs:(saved core)
  =.  core  (add-blob core 'application/x-tar' abandoned)
  =/  legacy  (add-blob core 'application/json' (manifest engine-octs %.y))
  =/  broken  (add-blob core 'application/json' (as-octs:mimes:html '{}'))
  =.  core  (add-blob core 'application/wasm' (as-octs:mimes:html 'partial'))
  =/  clean
    |=  [c=agent:gall who=[ship ?]]
    =^  res  c  (send c who %'DELETE' url ~ ~)
    [(status res) rwkv-blobs:(saved c)]
  =/  refuse
    |=  target=@t
    =/  before  rwkv-blobs:(saved core)
    =^  res  core  (send core owner %'DELETE' target ~ ~)
    ?>  =(before rwkv-blobs:(saved core))
    [(status res) (json-text (need (de:json:html q:(need data.res))) 'code')]
  =/  evict
    |=  root=octs
    ^-  tang
    =/  c  (add-blob ag 'application/wasm' engine-octs)
    =.  c  (add-blob c 'application/octet-stream' weights)
    =.  c  (add-blob c 'application/x-tar' source)
    =.  c  (add-blob c 'application/json' root)
    =/  before  rwkv-blobs:(saved c)
    =^  denied   c  (send c forged %'DELETE' (blob-url root) ~ ~)
    =/  kept  (clean c owner)
    =^  removed  c  (send c owner %'DELETE' (blob-url root) ~ ~)
    ;:  weld
      (expect-eq !>(403) !>((status denied)))
      (expect-eq !>([204 before]) !>(kept))
      (expect-eq !>(204) !>((status removed)))
      (expect-eq !>(3) !>(~(wyt by rwkv-blobs:(saved c))))
      (expect-eq !>([204 ~]) !>((clean c owner)))
    ==
  ;:  weld
    (expect-eq !>([400 'invalid-sha256']) !>((refuse '/apps/seer/rwkv/bad')))
    (expect-eq !>([404 'not-found']) !>((refuse (blob-url (as-octs:mimes:html 'missing')))))
    (expect-eq !>([409 'active-manifest']) !>((refuse (blob-url current))))
    (expect-eq !>([409 'not-a-manifest']) !>((refuse engine-url)))
    (evict current)
    (evict (manifest engine-octs %.y))
    (expect-eq !>(6) !>(~(wyt by protected)))
    (expect-eq !>([403 rwkv-blobs:(saved core)]) !>((clean core guest)))
    (expect-eq !>([403 rwkv-blobs:(saved core)]) !>((clean core forged)))
    (expect-eq !>([204 protected]) !>((clean core owner)))
    (expect-eq !>([204 rwkv-blobs:(saved legacy)]) !>((clean legacy owner)))
    (expect-eq !>([409 rwkv-blobs:(saved missing)]) !>((clean missing owner)))
    (expect-eq !>([409 rwkv-blobs:(saved broken)]) !>((clean broken owner)))
  ==
::
::  +agent-via: .core reloaded under .bowl
::
++  agent-via
  |=  [core=agent:gall =bowl:gall]
  ^-  agent:gall
  +:(on-load:~(. seer-agent bowl) on-save:core)
::
++  test-login-query
  ^-  tang
  =/  target  '/apps/seer/activity?operation-id=a%2Bb+c%26d&digest=0x0'
  =/  res  -:(get-blob ag guest target)
  =/  location  (need (get-header:http 'location' headers.response-header.res))
  =/  parsed  (rush location ;~(plug apat:de-purl:html yque:de-purl:html))
  ;:  weld
    (expect-eq !>(307) !>((status res)))
    (expect-eq !>(`[[~ ['~' %login ~]] ~[['redirect' target]]]) !>(parsed))
  ==
::
::  Eyre redirects visitors on page and action routes. Even a short
::  blob path gets the store's 403 instead of a login redirect.
::
++  test-guest-requests-from-eyre
  ^-  tang
  =/  url  (blob-url engine-octs)
  =/  core  ag
  =^  stored   core  (put-blob core owner url 'application/wasm' engine-octs)
  =^  root     core  (get-blob core guest '/apps/seer')
  =^  slash    core  (get-blob core guest '/apps/seer/')
  =^  short    core  (get-blob core guest '/apps/seer/rwkv/00')
  =^  visitor  core  (get-blob core stranger '/apps/seer')
  =/  body  (crip "name=deck&title=Deck&idempotency-epoch={(trip (peek-epoch ag))}&operation-id=create")
  =^  refused  core  (send core forged %'POST' '/apps/seer/actions/new-stack' ~ `(as-octs:mimes:html body))
  ;:  weld
    (expect-eq !>(201) !>((status stored)))
    (expect-eq !>(307) !>((status root)))
    (expect-eq !>(307) !>((status slash)))
    (expect-eq !>([[403 ~] ~]) !>(short))
    (expect-eq !>(307) !>((status visitor)))
    (expect-eq !>(307) !>((status refused)))
    (expect-eq !>(~) !>(stacks:(saved core)))
  ==
::
++  test-malformed-store-requests
  ^-  tang
  =/  core  ag
  =/  path  -:(get-blob core guest '/apps/seer/rwkv/%')
  =/  query  -:(get-blob core stranger '/apps/seer/rwkv/00?bad=%zz')
  =/  put  -:(put-blob core forged '/apps/seer/%72wkv/%zz' 'application/wasm' engine-octs)
  =/  page  -:(get-blob core guest '/apps/seer/rwkv-loader.js?bad=%')
  =/  other  -:(get-blob core guest '/apps/seer/rwkvx/%')
  =/  partial  -:(get-blob core guest '/apps/seer/rwkv%zz/00')
  ;:  weld
    (expect-eq !>([[403 ~] ~]) !>(path))
    (expect-eq !>([[403 ~] ~]) !>(query))
    (expect-eq !>([[403 ~] ~]) !>(put))
    (expect-eq !>(307) !>((status page)))
    (expect-eq !>(307) !>((status other)))
    (expect-eq !>(307) !>((status partial)))
  ==
::
::  only eyre carries http, for a guest as for the owner. a local agent
::  poking a request or watching a response is refused, also on the id of
::  a live request eyre is watching. so is another ship over ames, whose
::  deal gall delivers with the same empty provenance as a guest's but
::  on its own duct, and a guest's deal for a request eyre is not
::  watching as that guest
::
++  test-http-only-from-eyre
  ^-  tang
  =/  url  (blob-url engine-octs)
  =/  core  ag
  =^  stored  core  (put-blob core owner url 'application/wasm' engine-octs)
  =/  request=inbound-request:eyre
    %*(. *inbound-request:eyre authenticated %.y, request [%'GET' url ~ ~])
  =/  poke
    |=  =bowl:gall
    |.((browser-poke 0 (agent-via core bowl) 'blob' request))
  =/  watch
    |=  =bowl:gall
    |.((on-watch:(agent-via core bowl) /http-response/blob))
  =/  remote=bowl:gall
    %*  .  (eyre-bowl ~nec 'blob')
      sup  (~(put by *bitt:gall) ~[/gall/sys/req/[(scot %p ~nec)]/seer] ~nec /http-response/blob)
    ==
  =/  hood=bowl:gall      %*(. bol sap /gall/hood)
  =/  dojo=bowl:gall      %*(. (eyre-bowl ~zod 'blob') sap /gall/dojo)
  =/  unwatched=bowl:gall  %*(. bol src guest-id, sap ~)
  =/  elsewhere=bowl:gall  (eyre-bowl guest-id 'other')
  =/  channel=bowl:gall
    %*  .  (eyre-bowl guest-id 'blob')
      sup  (~(put by *bitt:gall) ~[/eyre/channel/subscription/session/1] guest-id /http-response/blob)
    ==
  =/  mismatch=bowl:gall
    %*  .  (eyre-bowl guest-id 'blob')
      sup  (~(put by *bitt:gall) ~[/eyre/watch-response/other] guest-id /http-response/blob)
    ==
  =/  mixed  channel(sup (~(put by sup.channel) ~[/eyre/watch-response/blob] guest-id /http-response/blob))
  ;:  weld
    (expect-eq !>(201) !>((status stored)))
    (expect-success (poke (eyre-bowl ~zod 'blob')))
    (expect-success (poke (eyre-bowl guest-id 'blob')))
    (expect-success (poke (eyre-bowl ~nec 'blob')))
    (expect-success (watch (eyre-bowl ~zod 'blob')))
    (expect-success (watch (eyre-bowl guest-id 'blob')))
    (expect-success (watch (eyre-bowl ~nec 'blob')))
    (expect-fail (poke hood))
    (expect-fail (poke dojo))
    (expect-fail (poke remote))
    (expect-fail (poke unwatched))
    (expect-fail (poke elsewhere))
    (expect-fail (watch hood))
    (expect-fail (watch dojo))
    (expect-fail (watch remote))
    (expect-fail (watch unwatched))
    (expect-fail (watch elsewhere))
    (expect-fail (watch channel))
    (expect-fail (watch mismatch))
    (expect-fail (watch mixed))
  ==
::
::  Debug watches must not bypass +on-watch or keep receiving events
::  if they were already open before a reload.
::
++  test-no-debug-watches
  ^-  tang
  =/  stranger  ~(. seer-agent %*(. bol src ~nec, sap ~))
  =/  guest  ~(. seer-agent (eyre-bowl guest-id 'blob'))
  =/  subs=bitt:gall
    (my ~[[~[/one] ~nec /verb/events] [~[/two] guest-id /verb/events-plus]])
  =/  core  (agent-via ag %*(. bol sup subs))
  =/  cards  -:(run core [%new-stack %s1 'Stack' ~])
  =/  events
    %+  murn  cards
    |=  c=card:agent:gall
    ^-  (unit path)
    ?.  ?=([%give %fact [[%verb *] ~] *] c)  ~
    `i.paths.p.c
  ;:  weld
    (expect-fail |.((on-watch:stranger /verb/events)))
    (expect-fail |.((on-watch:guest /verb/events-plus)))
    (expect-eq !>(~) !>(events))
  ==
::
::  /seer-primary carries every library delta and /seertile the due
::  count: this ship, and its own browser through eyre, may watch them;
::  another ship or a guest is refused before it is added, while a
::  shared stack stays open to any ship
::
++  test-local-feeds-are-owner-only
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack one' ~])
  =/  watch
    |=  [=bowl:gall =path]
    |.((on-watch:(agent-via core bowl) path))
  =/  stranger=bowl:gall  %*(. bol src ~nec, sap ~)
  =/  guest=bowl:gall  (eyre-bowl guest-id 'blob')
  ;:  weld
    (expect-success (watch bol /seer-primary))
    (expect-success (watch bol /seertile))
    (expect-success (watch (eyre-bowl ~zod 'blob') /seer-primary))
    (expect-fail (watch stranger /seer-primary))
    (expect-fail (watch stranger /seertile))
    (expect-fail (watch guest /seer-primary))
    (expect-fail (watch guest /seertile))
    (expect-success (watch stranger /stack/s1))
  ==
::
++  shared-peer
  ^-  agent:gall
  =/  peer  ~(. seer-agent %*(. bol our ~nec, src ~nec))
  (do peer [%new-stack %shared 'Remote' ~])
::
::  The owner, a guest and a follower can watch the same path. Check
::  the whole snapshot against the cards before either was graded.
::
++  stack-feed-peer
  ^-  agent:gall
  =/  peer  shared-peer
  =.  peer  (do peer [%new-item ~nec ~nec %shared %c1 'A' *perm-config 'one' 'back'])
  (do peer [%new-item ~nec ~nec %shared %c2 'B' *perm-config 'two' 'back'])
::
++  stack-feed-watch
  |=  [peer=agent:gall who=ship]
  ^-  cage
  =/  bowl=bowl:gall  %*(. bol our ~nec, src who, sap ~)
  =/  cards
    %+  skim  -:(on-watch:(agent-via peer bowl) /stack/shared)
    |=(c=card:agent:gall ?=([%give %fact * %seer-stack *] c))
  ?>  ?=([[%give %fact ~ %seer-stack *] ~] cards)
  cage.p.i.cards
::
++  test-stack-feed-snapshot
  ^-  tang
  =/  peer  (do stack-feed-peer [%edit-item ~nec %shared %c1 'Port light' *perm-config 'What colour is the port light?' 'Red.'])
  =.  peer  (do peer [%edit-item ~nec %shared %c2 'Starboard light' *perm-config 'What colour is the starboard light?' 'Green.'])
  =/  fresh  (need (peek-stack peer %shared))
  =.  peer  (do peer [%answered-item ~nec %shared %c1 %easy])
  =.  peer  (do peer [%answered-item ~nec %shared %c1 %hard])
  =/  full  (need (peek-stack peer %shared))
  =/  public  fresh(review-items ~)
  =/  remote  (agent-via peer %*(. bol our ~nec, src ~zod, sap ~))
  ;:  weld
    (expect-fail |.((on-watch:remote /seer-primary)))
    (expect-eq !>(`fixed-now) !>(last-review:(~(got by items.full) %c1)))
    (expect-eq !>(%.y) !>((~(has by review-items.full) %c2)))
    (expect-eq !>(full) q:(stack-feed-watch peer ~nec))
    (expect-eq !>(public) q:(stack-feed-watch peer ~zod))
    (expect-eq !>(public) q:(stack-feed-watch peer guest-id))
  ==
::
::  Deliver the publisher's actual watch reply and edit fact to the
::  follower. An answer must reach only the local feed, even with
::  watchers already registered when the publisher reloads.
::
++  test-stack-feed-follow
  ^-  tang
  =/  subs=bitt:gall
    %-  my
    :~  [~[/local] ~nec /stack/shared]
        [~[/remote] ~zod /stack/shared]
        [~[/guest] guest-id /stack/shared]
    ==
  =/  peer  (agent-via stack-feed-peer %*(. bol our ~nec, src ~nec, sup subs))
  =/  core  ag
  =^  moves  core  (run core [%import ~nec %shared])
  =/  wire  /import/~nec/shared
  =/  watch=card:agent:gall  [%pass wire %agent [~nec %seer] %watch /stack/shared]
  =.  core  +:(on-agent:core wire [%fact (stack-feed-watch peer ~zod)])
  =/  first  (followed core)
  =^  answer  peer  (run peer [%answered-item ~nec %shared %c1 %good])
  =/  graded  (need (peek-stack peer %shared))
  =/  edit=action  [%edit-item ~nec %shared %c1 'Edited' *perm-config 'changed' 'back']
  =^  edits  peer  (run peer edit)
  =/  facts
    |=  [cards=(list card:agent:gall) at=path]
    %+  murn  cards
    |=  =card:agent:gall
    ^-  (unit primary-delta)
    ?.  ?=([%give %fact *] card)  ~
    ?.  (lien paths.p.card |=(p=path =(p at)))  ~
    `!<(primary-delta q.cage.p.card)
  =/  updates  (facts edits /stack/shared)
  =/  expected  (need (peek-stack (do stack-feed-peer edit) %shared))
  =/  shared  expected(review-items ~)
  =/  fact  [%fact %seer-primary-delta !>((snag 0 updates))]
  =^  changed  core  (on-agent:core wire fact)
  =^  repeated  core  (on-agent:core wire fact)
  =/  deletion=primary-delta  [%delete-stack ~nec %shared]
  =/  removed  -:(on-agent:core wire [%fact %seer-primary-delta !>(deletion)])
  =/  copied  (need (peek-stack (do core [%copy-stack ~nec %shared %.y]) %shared))
  ;:  weld
    (expect-eq !>(%.y) !>((lien moves |=(c=card:agent:gall =(c watch)))))
    (expect-eq !>(~) !>(review-items.first))
    (expect-eq !>(~) !>((facts answer /stack/shared)))
    %+  expect-eq  !>(~[[%update-stack ~nec graded]])
    !>((skim (facts answer /seer-primary) |=(d=primary-delta ?=(%update-stack -.d))))
    (expect-eq !>(~[[%update-stack ~nec shared]]) !>(updates))
    (expect-eq !>(updates) !>((facts changed /seer-primary)))
    (expect-eq !>(~) !>((facts repeated /seer-primary)))
    (expect-eq !>(~[deletion]) !>((facts removed /seer-primary)))
    (expect-eq !>(~) !>((facts changed /stack/shared)))
    (expect-eq !>(~) !>((facts removed /stack/shared)))
    (expect-eq !>(shared) !>((followed core)))
    (expect-eq !>('Edited') !>(title.content:(~(got by items.copied) %c1)))
  ==
::
++  stack-feed-plan
  |=  [peer=agent:gall op=state-operation]
  =/  fences  (capture-preconditions:effects ~nec versions.operating:(saved peer) ~[op])
  =/  staged  (do peer [%propose-change %plan 'Update' 'Update card' ~[op] fences])
  =/  digest  (need plan:(~(got by changes:(peek-ai staged)) %plan))
  (run staged [%apply-change %plan digest])
::
++  test-stack-feed-ends-on-delete
  ^-  tang
  =/  subs=bitt:gall  (my ~[[~[/one] ~zod /stack/shared] [~[/two] guest-id /stack/shared]])
  =/  peer  (agent-via stack-feed-peer %*(. bol our ~nec, src ~nec, sup subs))
  =/  wire  /import/~nec/shared
  =/  core  +:(on-agent:ag wire [%fact (stack-feed-watch peer ~zod)])
  =/  check
    |=  cards=(list card:agent:gall)
    ^-  tang
    =/  gifts
      %+  skim  cards
      |=  c=card:agent:gall
      |(?=([%give %kick *] c) ?=([%give %fact [[%stack *] *] *] c))
    ?>  ?=([[%give %fact [[%stack %shared ~] ~] %seer-primary-delta *] *] gifts)
    =/  delta  !<(primary-delta q.cage.p.i.gifts)
    =^  removed  core  (on-agent:core wire [%fact cage.p.i.gifts])
    ;:  weld
      (expect-eq !>([%delete-stack ~nec %shared]) !>(delta))
      (expect-eq !>(~[[%give %kick ~[/stack/shared] ~]]) !>(t.gifts))
      (expect-eq !>(~[[%pass wire %agent [~nec %seer] %leave ~]]) !>((passes removed)))
      (expect-eq !>(~) !>((passes -:(on-agent:core wire [%kick ~]))))
    ==
  =/  op=state-operation  [%delete-stack %shared '' '' '' '' 'Remote' '' '']
  ;:  weld
    (check -:(run peer [%delete-stack ~nec %shared]))
    (check -:(stack-feed-plan peer op))
  ==
::
++  test-queue-plan-stays-local
  ^-  tang
  =/  subs=bitt:gall  (my ~[[~[/remote] ~zod /stack/shared]])
  =/  peer  (agent-via stack-feed-peer %*(. bol our ~nec, src ~nec, sup subs))
  =.  peer  (do peer [%answered-item ~nec %shared %c1 %good])
  =/  apply  |=(op=state-operation (stack-feed-plan peer op))
  =/  [cards=(list card:agent:gall) queued=agent:gall]
    (apply [%queue-card %shared %c1 '' '' '' 'A' 'one' 'back'])
  =/  edits  -:(apply [%edit-card %shared %c1 'A' 'changed' 'back' 'A' 'one' 'back'])
  =/  sent
    |=  [moves=(list card:agent:gall) feed=path]
    %+  lien  moves
    |=  c=card:agent:gall
    ?.  ?=([%give %fact * %seer-primary-delta *] c)  %.n
    (lien paths.p.c |=(p=path =(p feed)))
  =/  stack  (need (peek-stack queued %shared))
  ;:  weld
    (expect-eq !>(%.y) !>((~(has by review-items.stack) %c1)))
    (expect-eq !>(%.y) !>((sent cards /seer-primary)))
    (expect-eq !>(%.n) !>((sent cards /stack/shared)))
    (expect-eq !>(%.y) !>((sent edits /stack/shared)))
  ==
::
::  all blobs together stay within +rwkv-store-cap: an upload past it is
::  refused and not stored; one that lands exactly on it is stored, and
::  bytes already stored do not count twice
::
++  test-rwkv-blob-store-cap
  ^-  tang
  =/  huge=octs  [+(rwkv-store-cap) 0]
  =/  big=octs   [(sub rwkv-store-cap 10) 0]
  =/  eleven=octs  (as-octs:mimes:html 'eleven byte')
  =/  ten=octs     (as-octs:mimes:html 'ten bytes!')
  =/  bin  'application/octet-stream'
  =/  core  ag
  =^  alone      core  (put-blob core owner (blob-url huge) bin huge)
  =^  big-put    core  (put-blob core owner (blob-url big) bin big)
  =^  over       core  (put-blob core owner (blob-url eleven) bin eleven)
  =^  over-get   core  (get-blob core owner (blob-url eleven))
  =^  fits       core  (put-blob core owner (blob-url ten) bin ten)
  =^  big-again  core  (put-blob core owner (blob-url big) bin big)
  =^  ten-get    core  (get-blob core owner (blob-url ten))
  ;:  weld
    (expect-eq !>(413) !>((status alone)))
    (expect-eq !>(201) !>((status big-put)))
    (expect-eq !>(413) !>((status over)))
    (expect-eq !>(404) !>((status over-get)))
    (expect-eq !>(201) !>((status fits)))
    (expect-eq !>(204) !>((status big-again)))
    (expect-eq !>(`(unit octs)``ten) !>(data.ten-get))
  ==
::
::  rwkv: fixtures and queue scheduling
::
++  peek-queue
  |=  core=agent:gall
  ^-  (list review)
  (need ((soft (list review)) (peek-noun core /x/review)))
++  peek-rwkv
  |=  core=agent:gall
  ^-  json
  (need ((soft json) (peek-noun core /x/rwkv)))
::  +head-of: the head the /x/rwkv scry names; a batch must cite it
::
++  head-of
  |=  core=agent:gall
  ^-  @ud
  =/  top  (json-field (peek-rwkv core) 'head')
  ?>  ?=(%n -.top)
  (rash p.top dem)
::  +rwkv-ids: the ids of the revlog rows the /x/rwkv scry hands the
::  engine
::
++  rwkv-ids
  |=  core=agent:gall
  ^-  (list @ud)
  (ids-in (peek-rwkv core))
::  +ids-in: the ids of the revlog rows in one /x/rwkv reply
::
++  ids-in
  |=  rwkv=json
  ^-  (list @ud)
  %+  turn  (json-rows rwkv 'revlog')
  |=  row=json
  =/  id  (json-field row 'id')
  ?>  ?=(%n -.id)
  (rash p.id dem)
::  +peek-rwkv-held: the /x/rwkv read of a page that holds the revlog's
::  first .have answers, got with .head. both are text, spelled as the
::  loader spells them in the URL
::
++  peek-rwkv-held
  |=  [core=agent:gall have=@t head=@t]
  ^-  json
  (need ((soft json) (peek-noun core /x/rwkv/[have]/[head])))
::  +digits: .n as a browser writes it, with no dots
::
++  digits
  |=  n=@ud
  ^-  @t
  (crip ((d-co:co 1) n))
::  +rwkv-deck: c1..c5 due under sm-2, then c1 answered, so revlog id 0
::  is the newest and the sm-2 queue is c2..c5
::
++  rwkv-deck
  ^-  agent:gall
  =/  core  (deck-with-cards 'Stack one' ~[%c1 %c2 %c3 %c4 %c5])
  (do core [%answered-item ~zod %s1 %c1 %good])
::  give due cards a live replay without changing the sm-2 queue
::
++  rwkv-answered
  |=  [core=agent:gall names=(list @tas)]
  ^-  agent:gall
  |-
  ?~  names  core
  =.  core  (do core [%answered-item ~zod %s1 i.names %good])
  =.  core  (do core [%raise-item ~zod %s1 i.names])
  $(names t.names)
::
::  +pinned-artifact: the artifact-hash +rwkv-on pins and +predict cites
::
++  pinned-artifact  0xabcd
++  predict
  |=  [top=@ud rows=(list [@tas @rd])]
  ^-  action
  :^  %rwkv-predictions  top  pinned-artifact
  %-  malt
  (turn rows |=([item=@tas p=@rd] [`card-key`[~zod %s1 item] p]))
++  card-in
  |=  item=@tas
  ^-  review
  [~zod %s1 item]
::  +rwkv-on: default config, enabled, pinned to +pinned-artifact, with a
::  queue cap
::
++  rwkv-on
  |=  max=@ud
  ^-  rwkv-config
  =/  cfg  rwkv-default
  %=  cfg
    enabled        %.y
    max-daily      max
    artifact-url   `'https://cdn.example/m.json'
    artifact-hash  `pinned-artifact
  ==
::
++  test-rwkv-disabled-keeps-sm2-queue
  ^-  tang
  =/  core  rwkv-deck
  =/  sm2  (peek-queue core)
  =/  cfg  (rwkv-on 200)
  =.  core  (do core [%set-rwkv-config cfg(enabled %.n)])
  =.  core  (do core (predict (head-of core) ~[[%c1 .~0.1]]))
  ;:  weld
    (expect-eq !>(4) !>((lent sm2)))
    (expect-eq !>(sm2) !>((peek-queue core)))
  ==
::
++  test-rwkv-fresh-orders-by-retrievability
  ^-  tang
  =/  core  (rwkv-answered rwkv-deck ~[%c2 %c3 %c4])
  =.  core  (do core [%set-rwkv-config (rwkv-on 2)])
  =.  core
    (do core (predict (head-of core) ~[[%c1 .~0.5] [%c2 .~0.9] [%c3 .~0.2] [%c4 .~0.7]]))
  =/  two  (peek-queue core)
  =.  core  (do core [%set-rwkv-config (rwkv-on 3)])
  =/  three  (peek-queue core)
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  uncapped  (peek-queue core)
  ;:  weld
    (expect-eq !>(b+%.y) !>((json-field (peek-rwkv core) 'fresh')))
    ::  c3, c1, c4 below target, ascending; then unpredicted c5 from sm-2.
    ::  c2 is at the target, not below it, and must not fall back to sm-2.
    ::  max-daily caps the whole queue, fallback included.
    (expect-eq !>(`(list review)`~[(card-in %c3) (card-in %c1)]) !>(two))
    (expect-eq !>(`(list review)`~[(card-in %c3) (card-in %c1) (card-in %c4)]) !>(three))
    (expect-eq !>(`(list review)`~[(card-in %c3) (card-in %c1) (card-in %c4) (card-in %c5)]) !>(uncapped))
  ==
::
++  test-read-effective-review-queue
  ^-  tang
  =/  core  (rwkv-answered rwkv-deck ~[%c2])
  =.  core  (do core [%set-rwkv-config (rwkv-on 2)])
  =/  stacks  %*(. read-query kind %stack)
  =/  cards  %*(. read-query kind %card, stack `%s1, limit 1)
  =/  first  (peek-read core cards)
  =/  overview  (peek-context core)
  =/  before  (peek-read core stacks)
  =.  core  (do core (predict (head-of core) ~[[%c1 .~0.1] [%c2 .~0.99]]))
  =/  queue  (peek-queue core)
  =/  resumed  (peek-read core %*(. read-query since `(json-text overview 'watermark')))
  =/  counts  (json-field (json-field resumed 'counts') 'card')
  =/  page  (peek-read core stacks(since `(json-text before 'watermark')))
  =/  row  (snag 0 (json-rows page 'stacks'))
  =/  expired  (peek-read core cards(cursor `(json-text first 'next_cursor')))
  =/  selected  cards(id `%c1)
  =/  fresh  (peek-read core selected)
  =/  included  (snag 0 (json-rows fresh 'cards'))
  =/  excluded  (snag 0 (json-rows (peek-read core cards(id `%c2)) 'cards'))
  =/  later  (when core (add fixed-now rwkv-max-age))
  =/  reverted  (peek-read later selected(since `(json-text fresh 'watermark')))
  =/  other  (peek-read core %*(. read-query owner `~nec))
  ;:  weld
    (expect-eq !>(2) !>((lent queue)))
    (expect-eq !>((card-in %c1)) !>((snag 0 queue)))
    (expect-eq !>(n+'2') !>((json-field counts 'review_queued')))
    (expect-eq !>(n+'4') !>((json-field counts 'sm2_review_queued')))
    (expect-eq !>(n+'0') !>((json-field (json-field (json-field other 'counts') 'card') 'review_queued')))
    (expect-eq !>(n+'2') !>((json-field row 'review_count')))
    (expect-eq !>(n+'4') !>((json-field row 'sm2_review_count')))
    (expect-eq !>('snapshot-expired') !>((json-text expired 'status')))
    (expect-eq !>(b+%.y) !>((json-field included 'queued')))
    (expect-eq !>(b+%.n) !>((json-field included 'sm2_queued')))
    (expect-eq !>(b+%.n) !>((json-field excluded 'queued')))
    (expect-eq !>(b+%.y) !>((json-field excluded 'sm2_queued')))
    (expect-eq !>(b+%.n) !>((json-field (snag 0 (json-rows reverted 'cards')) 'queued')))
  ==
::
::  cards with equal scores keep the order the queue lists cards in, as
::  they always have, however many share a score; 0 and -0 are equal
::  scores, so cards scored with either keep that order too
::
++  test-rwkv-equal-scores-keep-card-order
  ^-  tang
  =/  core  (rwkv-answered rwkv-deck ~[%c2 %c3 %c4 %c5])
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  tied=(list @tas)
    %+  murn  ~(val by items:(need (peek-stack core %s1)))
    |=(=item ?:(=(%c3 name.item) ~ `name.item))
  =/  halves=(list [@tas @rd])
    (turn tied |=(name=@tas [name .~0.5]))
  =/  zeros=(list [@tas @rd])
    p:(spin tied & |=([name=@tas plus=?] [[name ?:(plus .~0 .~-0)] !plus]))
  =/  queue
    |=  rows=(list [@tas @rd])
    ^-  (list @tas)
    =/  scored  (do core (predict (head-of core) rows))
    (turn (peek-queue scored) |=(rev=review item.rev))
  ;:  weld
    (expect-eq !>(`(list @tas)`[%c3 tied]) !>((queue [[%c3 .~0.2] halves])))
    (expect-eq !>(`(list @tas)`(snoc tied %c3)) !>((queue [[%c3 .~0.5] zeros])))
  ==
::
::  min-daily counts unpredicted sm-2 cards before padding with the
::  lowest-r cards above target.
::
++  test-rwkv-floor-counts-fallback-first
  ^-  tang
  =/  core  (rwkv-answered rwkv-deck ~[%c2 %c3])
  =/  sm2  (peek-queue core)
  =/  cfg  (rwkv-on 200)
  =.  core  (do core [%set-rwkv-config cfg(min-daily 3)])
  =.  core  (do core (predict (head-of core) ~[[%c1 .~0.95] [%c2 .~0.99] [%c3 .~0.97]]))
  =/  floor-three  (peek-queue core)
  =.  core  (do core [%set-rwkv-config cfg(min-daily 4)])
  =/  floor-four  (peek-queue core)
  =/  unpredicted  (skip sm2 |=(rev=review ?=(?(%c2 %c3) item.rev)))
  ;:  weld
    (expect-eq !>(2) !>((lent unpredicted)))
    (expect-eq !>((weld unpredicted ~[(card-in %c1)])) !>(floor-three))
    (expect-eq !>((weld unpredicted ~[(card-in %c1) (card-in %c3)])) !>(floor-four))
  ==
::
++  test-rwkv-predictions-require-exact-replay
  ^-  tang
  =/  core  (rwkv-answered rwkv-deck ~[%c2])
  =.  core  (do core [%answered-item ~zod %s1 %c1 %good])
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  top  (head-of core)
  =/  exact  (command-for core (predict top ~[[%c1 .~0.2] [%c2 .~0.1]]))
  =.  core  (do-command core exact)
  =/  check
    |=  rows=(list [@tas @rd])
    ^-  tang
    =/  cmd  (command-for core (predict top rows))
    =/  after  (do-command core cmd)
    =/  receipt  (peek-receipt after cmd)
    ;:  weld
      (expect-eq !>('conflict') !>((json-text receipt 'status')))
      (expect-eq !>('replay-mismatch') !>((json-text receipt 'reason')))
      (expect-eq !>(predictions:(saved core)) !>(predictions:(saved after)))
      (expect-eq !>((peek-queue core)) !>((peek-queue after)))
    ==
  ;:  weld
    (expect-eq !>('ok') !>((json-text (peek-receipt core exact) 'status')))
    (expect-eq !>(b+%.y) !>((json-field (peek-rwkv core) 'fresh')))
    (check ~[[%c1 .~0.9]])
    (check ~[[%c1 .~0.9] [%c2 .~0.8] [%c3 .~0.1]])
    (check ~[[%c1 .~0.9] [%c3 .~0.1]])
  ==
::
++  test-rwkv-stale-predictions-fall-back
  ^-  tang
  =/  core  rwkv-deck
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  sm2  (peek-queue core)
  =.  core  (do core (predict 5 ~[[%c1 .~0.2]]))
  =/  rejected  (peek-queue core)
  =/  fresh-rejected  (json-field (peek-rwkv core) 'fresh')
  =.  core  (do core (predict (head-of core) ~[[%c1 .~0.2]]))
  =/  accepted  (peek-queue core)
  ::  a new answer makes the stored predictions stale
  =.  core  (do core [%answered-item ~zod %s1 %c2 %good])
  =/  later  (peek-queue core)
  ;:  weld
    (expect-eq !>(sm2) !>(rejected))
    (expect-eq !>(b+%.n) !>(fresh-rejected))
    (expect-eq !>(`(list review)`[(card-in %c1) sm2]) !>(accepted))
    (expect-eq !>(b+%.n) !>((json-field (peek-rwkv core) 'fresh')))
    (expect-eq !>((skip sm2 |=(rev=review =(%c2 item.rev)))) !>(later))
  ==
::
::  an answer's queue facts are the queue it leaves. a first answer
::  under fresh scores is the case to watch: until the graded row is
::  written, that answer is not live in the replay, so the scores look
::  fresh and the queue is the rwkv one; once it is written they are
::  stale and the queue is sm-2's. /seer-primary must get the latter,
::  and /seertile its length
::
++  test-rwkv-answer-facts-follow-the-grade
  ^-  tang
  =/  core  rwkv-deck
  =.  core  (do core [%set-rwkv-config (rwkv-on 1)])
  =.  core
    (do core (predict (head-of core) ~[[%c1 .~0.5]]))
  =/  held  (peek-queue core)
  =^  cards  core  (run core [%answered-item ~zod %s1 %c3 %good])
  =/  queue  (peek-queue core)
  =/  facts  (feed-facts cards)
  ;:  weld
    (expect-eq !>(`(list review)`~[(card-in %c1)]) !>(held))
    (expect-eq !>(b+%.n) !>((json-field (peek-rwkv core) 'fresh')))
    %+  expect-eq  !>(`(list review)`~[(card-in %c2) (card-in %c4) (card-in %c5)])
    !>((sort queue aor))
    (expect-eq !>(`(list (set review))`~[(silt queue)]) !>(sets.facts))
    %+  expect-eq  !>(`(list json)`~[(pairs:enjs:format ~[review+(numb:enjs:format 3)])])
    !>(counts.facts)
  ==
::
::  predictions expire by ship time: with no new answer, sm-2 due cards
::  held back by high scores come back once the scores are too old.
::
++  test-rwkv-predictions-expire-by-time
  ^-  tang
  ::  keep c1 scheduled past the reload that expires the scores
  =/  core  (do rwkv-deck [%answered-item ~zod %s1 %c1 %good])
  =.  core  (rwkv-answered core ~[%c2 %c3 %c4 %c5])
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  sm2  (peek-queue core)
  =/  scores  (predict (head-of core) ~[[%c1 .~0.99] [%c2 .~0.99] [%c3 .~0.99] [%c4 .~0.99] [%c5 .~0.99]])
  =^  sent  core  (run core scores)
  =/  held  (peek-queue core)
  =/  wire  /rwkv-expiry/(scot %da fixed-now)
  =/  due  (add fixed-now rwkv-max-age)
  =/  scheduled  (wait-on sent wire)
  ?~  scheduled  (expect-eq !>(`due) !>(scheduled))
  =/  refreshed  (do (when core (add fixed-now ~s5)) scores)
  =^  old  refreshed  (on-arvo:(when refreshed due) wire wake)
  =/  expired  (when core due)
  =^  facts  expired  (on-arvo:expired wire wake)
  =^  repeated  expired  (on-arvo:expired wire wake)
  =/  reload  ~(. seer-agent %*(. bol now due))
  =^  restored  reload  (on-load:reload on-save:core)
  =.  core  (at-time core (add fixed-now (sub rwkv-max-age ~s1)))
  =/  still  (peek-queue core)
  =.  core  (at-time core (add fixed-now rwkv-max-age))
  ;:  weld
    (expect-eq !>(4) !>((lent sm2)))
    (expect-eq !>(`(list review)`~) !>(held))
    (expect-eq !>(`(list review)`~) !>(still))
    (expect-eq !>(due) !>(u.scheduled))
    (expect-queue-facts held facts expired)
    (expect-queue-facts held restored reload)
    (expect-eq !>(held) !>((peek-queue refreshed)))
    (expect-eq !>([~ ~]) !>((feed-facts old)))
    (expect-eq !>([~ ~]) !>((feed-facts repeated)))
    (expect-eq !>(sm2) !>((peek-queue core)))
    (expect-eq !>(b+%.n) !>((json-field (peek-rwkv core) 'fresh')))
  ==
::
::  A saved prediction batch expires on load. No private fact can
::  precede the removal of a non-owner already watching either feed.
::
++  test-reload-closes-foreign-local-feeds
  ^-  tang
  ::  only prediction expiry should publish on this reload
  =/  core  (do rwkv-deck [%answered-item ~zod %s1 %c1 %good])
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =.  core  (do core (predict (head-of core) ~[[%c1 .~0.1]]))
  =/  subs=bitt:gall
    %-  my
    :~  [~[/one] ~nec /seer-primary]
        [~[/two] ~nec /seer-primary]
        [~[/guest] guest-id /seertile]
        [~[/local] ~zod /seer-primary]
        [~[/tile] ~zod /seertile]
        [~[/public] ~nec /stack/s1]
    ==
  =/  reload  ~(. seer-agent %*(. bol sup subs, now (add fixed-now rwkv-max-age)))
  =/  events
    %+  murn  -:(on-load:reload on-save:core)
    |=  c=card:agent:gall
    ^-  (unit [kind=@tas feeds=(list path) target=(unit ship)])
    ?:  ?=([%give %kick *] c)  `[%kick paths.p.c ship.p.c]
    ?.  ?=([%give %fact [[?(%seer-primary %seertile) ~] ~] *] c)  ~
    `[%fact paths.p.c ~]
  =/  kicks  ~[[%kick ~[/seer-primary] `~nec] [%kick ~[/seertile] `guest-id]]
  ;:  weld
    (expect-eq !>((sort kicks aor)) !>((sort (scag 2 events) aor)))
    %+  expect-eq  !>(~[[%fact ~[/seer-primary] ~] [%fact ~[/seertile] ~]])
    !>((slag 2 events))
  ==
::
++  stack-plan
  ^-  [stack-op=state-operation card-op=state-operation fences=(list entity-precondition)]
  :+  [%create-stack %planned '' 'Planned' '' '' '' '' '']
    [%create-card %planned %card 'Card' 'front' 'back' '' '' '']
  ~[[[%stack ~zod %root %planned] ~ %.y %.n] [[%card ~zod %planned %card] ~ %.y %.y]]
::
::  +feed-facts: the queue sets /seer-primary and the due counts
::  /seertile get from one event's cards, in order
::
++  feed-facts
  |=  cards=(list card:agent:gall)
  ^-  [sets=(list (set review)) counts=(list json)]
  :-  %+  murn  cards
      |=  =card:agent:gall
      ^-  (unit (set review))
      ?.  ?=([%give %fact [[%seer-primary ~] ~] %seer-primary-delta *] card)  ~
      =/  del  !<(primary-delta q.cage.p.card)
      ?.  ?=(%update-review -.del)  ~
      `+.del
  %+  murn  cards
  |=  =card:agent:gall
  ^-  (unit json)
  ?.  ?=([%give %fact [[%seertile ~] ~] %json *] card)  ~
  `!<(json q.cage.p.card)
::  +expect-queue-facts: an event that changes the review queue sends
::  the queue it leaves, as the last set /seer-primary and the last
::  count /seertile get from it. sending none, or a queue computed
::  before the event's last write, fails; an event that leaves the
::  queue as it was may send nothing
::
++  expect-queue-facts
  |=  [before=(list review) cards=(list card:agent:gall) core=agent:gall]
  ^-  tang
  =/  queue  (peek-queue core)
  =/  facts  (feed-facts cards)
  ?:  ?&  =((silt before) (silt queue))
          ?=(~ sets.facts)
          ?=(~ counts.facts)
      ==
    ~
  ;:  weld
    %+  expect-eq  !>(`(unit (set review))``(silt queue))
    !>(?~(sets.facts ~ `(rear sets.facts)))
    %+  expect-eq
      !>(`(unit json)``(pairs:enjs:format ~[review+(numb:enjs:format (lent queue))]))
    !>(?~(counts.facts ~ `(rear counts.facts)))
  ==
::
::  A second command has its own receipt. Neither it nor the scheduled
::  wake should republish a card that is already due.
::
++  test-queued-repeats-stay-quiet
  ^-  tang
  =/  feeds
    |=  cards=(list card:agent:gall)
    %+  murn  cards
    |=  c=card:agent:gall
    ^-  (unit path)
    ?.  ?=([%give %fact [[?(%seer-primary %seertile) ~] ~] *] c)  ~
    `i.paths.p.c
  =/  check
    |=  act=action
    ^-  tang
    =/  core  rwkv-deck
    =/  before  (peek-queue core)
    =^  first  core  (run core act)
    =/  cmd  (command-for core act)
    =^  again  core  (on-poke:core %seer-action !>(cmd))
    =/  receipt  (~(got by receipts.operating:(saved core)) [epoch.cmd operation.cmd])
    =/  due  (add fixed-now ~m15)
    =/  timer  -:(on-arvo:(when core due) /review-schedule/s1/c1/(scot %da due) wake)
    ;:  weld
      (expect-eq !>(5) !>((lent (peek-queue core))))
      (expect-queue-facts before first core)
      (expect-eq !>([%ok %ok %none]) !>([status.receipt reason.receipt effect.receipt]))
      (expect-eq !>(~) !>((feeds again)))
      (expect-eq !>(~) !>((feeds timer)))
    ==
  ;:  weld
    (check [%raise-item ~zod %s1 %c1])
    (check [%review-stack ~zod %s1])
  ==
::
::  every event that changes the review queue tells /seer-primary and
::  /seertile the queue it leaves: adding, deleting, raising and
::  answering cards, a review timer, reviewing a stack, rwkv config and
::  scores, deleting a card the scores replayed, an applied change, a
::  copied stack and a deleted stack. each step states whether it moves
::  the queue, so a step that stops doing anything cannot pass unseen
::
++  test-queue-facts-follow-every-change
  ^-  tang
  =/  step
    |=  [core=agent:gall act=action moves=?]
    ^-  [tang agent:gall]
    =/  before  (peek-queue core)
    =^  cards  core  (run core act)
    :_  core
    %+  weld  (expect-queue-facts before cards core)
    (expect-eq !>(moves) !>(!=(before (peek-queue core))))
  =/  core  (rwkv-answered rwkv-deck ~[%c4])
  =^  added  core
    (step core [%new-item ~zod ~zod %s1 %c6 'Card' *perm-config 'front' 'back'] &)
  =^  deleted  core  (step core [%delete-item %s1 %c3] &)
  =^  raised  core  (step core [%raise-item ~zod %s1 %c1] &)
  =^  answered  core  (step core [%answered-item ~zod %s1 %c2 %good] &)
  =/  before  (peek-queue core)
  =^  cards  core
    (on-arvo:core /review-schedule/s1/c2/(scot %da (add fixed-now ~m15)) wake)
  =/  woken
    %+  weld  (expect-queue-facts before cards core)
    (expect-eq !>(&) !>(!=(before (peek-queue core))))
  =^  reviewed  core  (step core [%review-stack ~zod %s1] |)
  =^  configured  core  (step core [%set-rwkv-config (rwkv-on 200)] |)
  =^  scored  core
    (step core (predict (head-of core) ~[[%c1 .~0.5] [%c2 .~0.99] [%c4 .~0.2]]) &)
  =/  ranked  (peek-queue core)
  =^  replayed  core  (step core [%delete-item %s1 %c1] &)
  =/  create  stack-plan
  =.  core
    (do core [%propose-change %plan 'Create' 'Create two entities' ~[stack-op.create card-op.create] fences.create])
  =/  plan  (need plan:(~(got by changes:(peek-ai core)) %plan))
  =^  applied  core  (step core [%apply-change %plan plan] &)
  =/  peer  shared-peer
  =.  peer  (do peer [%new-item ~nec ~nec %shared %r1 'Card' *perm-config 'front' 'back'])
  =/  source  (need (peek-stack peer %shared))
  =.  core  +:(on-agent:core /import/~nec/shared [%fact %seer-stack !>(source)])
  =^  copied  core  (step core [%copy-stack ~nec %shared %.n] &)
  =^  gone  core  (step core [%delete-stack ~zod %s1] &)
  ;:  weld
    %+  expect-eq  !>(`(list review)`~[(card-in %c4) (card-in %c1)])
    !>((scag 2 ranked))
    added  deleted  raised  answered  woken  reviewed  configured  scored
    replayed  applied  copied  gone
  ==
::
++  expect-bad-request
  |=  [res=simple-payload:http code=@t]
  ^-  tang
  ?.  =(400 (status res))  (expect-eq !>(400) !>((status res)))
  =/  body  (need (de:json:html q:(need data.res)))
  (expect-eq !>(code) !>((json-text body 'code')))
::
++  test-http-ingress-defensive
  ^-  tang
  =/  core  ag
  =/  request
    |=  [method=method:http url=@t body=(unit octs)]
    -:(send core owner method url ~ body)
  =/  nul  (cat 3 '/apps/seer/rw' (lsh [3 1] 'kv'))
  =/  query  (cat 3 '/apps/seer/operation-result?operation-id=a' (lsh [3 1] 'b'))
  =/  bad  '/apps/seer/rwkv/bad'
  =/  extra  '/apps/seer/rwkv/bad/extra'
  =/  post  '/apps/seer/actions/rwkv-predictions'
  =/  short=octs  [12 'engine bytes!']
  =/  put  (put-blob core owner engine-url 'application/wasm' short)
  =/  st  (saved core)
  =.  rwkv-blobs.st  (~(put by rwkv-blobs.st) 0x1 [%'application/wasm' +(rwkv-store-cap) 0])
  =/  full  +:(on-load:ag !>([%4 st]))
  =/  info  -:(get-blob full owner '/apps/seer/rwkv')
  ;:  weld
    (expect-bad-request (request %'GET' nul ~) 'invalid-query')
    (expect-bad-request (request %'GET' query ~) 'invalid-query')
    (expect-bad-request -.put 'invalid-body')
    (expect-eq !>(~) !>(rwkv-blobs:(saved +.put)))
    (expect-bad-request (request %'DELETE' bad ~) 'invalid-sha256')
    (expect-bad-request (request %'PUT' bad ~) 'invalid-sha256')
    (expect-eq !>(405) !>((status (request %'DELETE' extra ~))))
    (expect-eq !>(405) !>((status (request %'PUT' extra ~))))
    (expect-eq !>(404) !>((status (request %'POST' extra `short))))
    (expect-eq !>(404) !>((status (request %'GET' bad ~))))
    (expect-bad-request (request %'POST' post `short) 'invalid-predictions')
    (expect-bad-request (request %'POST' post `(as-octs:mimes:html 'head=%')) 'invalid-predictions')
    (expect-eq !>(200) !>((status info)))
    %+  expect-eq  !>(n+'0')
    !>((json-field (need (de:json:html q:(need data.info))) 'remaining'))
  ==
::
++  prediction-row
  |=  [item=@t ppm=@t]
  ^-  @t
  (rap 3 ~['{"owner":"~zod","stack":"s1","item":"' item '","ppm":' ppm '}'])
::
++  check-prediction-form
  |=  $:  core=agent:gall
          top=@t  artifact=@t  rows=@t
          expected=(unit (map card-key @rd))
      ==
  ^-  tang
  =/  body
    %+  rap  3
    :~  'idempotency-epoch='  (peek-epoch core)  '&operation-id=batch'
        '&head='  top  '&artifact='  artifact
        '&predictions='  (crip (en-urlt:html (trip rows)))
    ==
  =/  sent  (send core owner %'POST' '/apps/seer/actions/rwkv-predictions' ~ `(as-octs:mimes:html body))
  ?~  expected  (expect-bad-request -.sent 'invalid-predictions')
  ?.  =(200 (status -.sent))  (expect-eq !>(200) !>((status -.sent)))
  =/  stored  (need predictions:(saved +.sent))
  (expect-eq !>(u.expected) !>(r.stored))
::
++  test-rwkv-predictions-form-bounds
  ^-  tang
  =/  core  (do rwkv-deck [%set-rwkv-config (rwkv-on 200)])
  =/  top  (digits (head-of core))
  =/  artifact  (crip ((x-co:co 64) pinned-artifact))
  =/  batch  |=(ppm=@t (rap 3 ~['[' (prediction-row 'c1' ppm) ']']))
  =/  reject  |=(rows=@t (check-prediction-form core top artifact rows ~))
  =/  row  (prediction-row 'c1' '1')
  =/  accept
    |=  [ppm=@t score=@rd]
    (check-prediction-form core top artifact (batch ppm) `(~(put by *(map card-key @rd)) [~zod %s1 %c1] score))
  ;:  weld
    (accept '0' .~0)
    (accept '1000000' .~1)
    (reject (batch '1000001'))
    (reject (batch '12345678901234567890123456789012345678901234567890'))
    (check-prediction-form core '123456789012345678901' artifact (batch '1') ~)
    (check-prediction-form core top (cat 3 '0' artifact) (batch '1') ~)
    (reject (rap 3 ~['[' row ',' row ']']))
    (reject '[')
    (reject row)
  ==
::
++  test-rwkv-predictions-seeded-property
  ^-  tang
  =/  core  (rwkv-answered rwkv-deck ~[%c2])
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  top  (digits (head-of core))
  =/  artifact  (crip ((x-co:co 64) pinned-artifact))
  =/  score  |=(ppm=@ud (div:rd (sun:rd ppm) (sun:rd 1.000.000)))
  =/  rng  ~(. og 0x7101)
  =/  left  120
  |-
  ?:  =(0 left)  ~
  =^  a  rng  (rads:rng 1.000.001)
  =^  b  rng  (rads:rng 1.000.001)
  =^  kind  rng  (rads:rng 10)
  =/  ppm  (digits b)
  =/  value=@t
    ?+  kind  ppm
      %0  (digits (add 1.000.001 b))
      %1  (rap 3 ~['"' ppm '"'])
      %2  (cat 3 ppm '.5')
      %3  (cat 3 '12345678' ppm)
    ==
  =/  first  (prediction-row 'c1' (digits a))
  =/  second  (prediction-row ?:(=(4 kind) 'c1' 'c2') value)
  =/  rows  (rap 3 ~['[' first ',' second ?:(=(5 kind) '' ']')])
  =/  expected=(unit (map card-key @rd))
    ?:  (lth kind 6)  ~
    `(malt `(list [card-key @rd])`~[[[~zod %s1 %c1] (score a)] [[~zod %s1 %c2] (score b)]])
  =/  errors  (check-prediction-form core top artifact rows expected)
  ?^  errors  [leaf+"Batch {<left>} {<kind>}" errors]
  $(left (dec left))
::
::  +post-predictions: deliver the loader's batch at .now, omitting
::  the query time only for an old loader
::
++  post-predictions
  |=  [core=agent:gall op=@t top=@ud rows=@t ms=(unit @t) now=@da]
  ^-  [res=simple-payload:http cards=(list card:agent:gall) core=agent:gall]
  =/  body=@t
    %-  crip
    ;:  weld
      "idempotency-epoch="  (trip (peek-epoch core))
      "&operation-id="  (trip op)
      "&head="  ((d-co:co 1) top)
      ?~(ms "" (weld "&now-ms=" (trip u.ms)))
      "&artifact="  ((x-co:co 64) pinned-artifact)
      "&predictions="  (en-urlt:html (trip rows))
    ==
  =/  request=inbound-request:eyre
    %*  .  *inbound-request:eyre
      authenticated  %.y
      request  [%'POST' '/apps/seer/actions/rwkv-predictions' ~ `[(met 3 body) body]]
    ==
  =/  bowl  (eyre-bowl ~zod 'blob')
  (exchange-in 0 ~(. core bowl(now now)) request)
::
::  the predictions post accepts imported ids but refuses foreign cards,
::  malformed rows and stale heads without replacing the stored scores
::
++  test-rwkv-predictions-post
  ^-  tang
  =/  imported  (@tas '0v5-q3les-klmn1-ljt4k')
  =/  core  rwkv-deck
  =.  core
    (do core [%new-item ~zod ~zod %s1 imported 'Card' *perm-config 'front' 'back'])
  =.  core  (rwkv-answered core ~[imported %c2])
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  sm2  (peek-queue core)
  =/  good=@t
    %-  crip
    ;:  weld
      "[\{\"owner\":\"~zod\",\"stack\":\"s1\",\"item\":\"0v5-q3les-klmn1-ljt4k\",\"ppm\":100000},"
      "\{\"owner\":\"~zod\",\"stack\":\"s1\",\"item\":\"c1\",\"ppm\":990000},"
      "\{\"owner\":\"~zod\",\"stack\":\"s1\",\"item\":\"c2\",\"ppm\":200000}]"
    ==
  =/  foreign=@t
    '[{"owner":"~sampel-palnet","stack":"s1","item":"c1","ppm":1}]'
  =/  bad=@t
    %-  crip
    ;:  weld
      "[\{\"owner\":\"~zod\",\"stack\":\"s1\",\"item\":\"c3\",\"ppm\":1},"
      "\{\"owner\":\"zod\",\"stack\":\"s1\",\"item\":\"c4\",\"ppm\":2}]"
    ==
  =/  twice=@t
    %-  crip
    ;:  weld
      "[\{\"owner\":\"~zod\",\"stack\":\"s1\",\"item\":\"c3\",\"ppm\":1},"
      "\{\"owner\":\"~zod\",\"stack\":\"s1\",\"item\":\"c3\",\"ppm\":2}]"
    ==
  =/  ms  (json-field (peek-rwkv core) 'now_ms')
  ?>  ?=(%n -.ms)
  =/  accepted  (post-predictions core 'good' (head-of core) good `p.ms fixed-now)
  =.  core  core.accepted
  =/  ranked  (peek-queue core)
  =/  refused  (post-predictions core 'foreign' (head-of core) foreign `p.ms fixed-now)
  =/  mismatch  (need (de:json:html q:(need data.res.refused)))
  =/  invalid  (post-predictions core.refused 'bad' (head-of core) bad `p.ms fixed-now)
  =/  after-bad  (peek-queue core.invalid)
  =/  duplicate  (post-predictions core.invalid 'twice' (head-of core) twice `p.ms fixed-now)
  =/  stale  (post-predictions core.duplicate 'stale' 5 good `p.ms fixed-now)
  =/  rest  (skip sm2 |=(rev=review |(=(%c2 item.rev) =(imported item.rev))))
  ;:  weld
    (expect-eq !>(200) !>((status res.accepted)))
    (expect-eq !>(`(list review)`[(card-in imported) (card-in %c2) rest]) !>(ranked))
    (expect-eq !>(409) !>((status res.refused)))
    (expect-eq !>('replay-mismatch') !>((json-text mismatch 'reason')))
    (expect-eq !>(400) !>((status res.invalid)))
    (expect-eq !>(ranked) !>(after-bad))
    (expect-eq !>(400) !>((status res.duplicate)))
    (expect-eq !>(409) !>((status res.stale)))
    (expect-eq !>(ranked) !>((peek-queue core.stale)))
  ==
::
++  test-rwkv-post-uses-query-time
  ^-  tang
  =/  core  (do rwkv-deck [%set-rwkv-config (rwkv-on 200)])
  =/  top  (head-of core)
  =/  rows  '[{"owner":"~zod","stack":"s1","item":"c1","ppm":100000}]'
  =/  at  (add fixed-now (div ~s1 2))
  =/  due  (add at rwkv-max-age)
  =/  first  (json-field (peek-rwkv core) 'now_ms')
  =/  second  (json-field (peek-rwkv (when core at)) 'now_ms')
  ?>  ?&(?=(%n -.first) ?=(%n -.second))
  ::  the scry can round up by a fraction of a millisecond
  =/  rounded  (post-predictions core 'rounded' top rows `p.second (sub at (div ~s1 4.000)))
  =/  newer  (post-predictions core 'newer' top rows `p.second (add fixed-now ~m1))
  =/  stored  (need predictions:(saved core.newer))
  =/  other  '[{"owner":"~zod","stack":"s1","item":"c1","ppm":990000}]'
  =/  older  (post-predictions core.newer 'older' top other `p.first (add fixed-now ~m2))
  =/  replay  (post-predictions core.newer 'newer' top rows `p.first (add fixed-now ~m2))
  =/  expired  (post-predictions core 'expired' top rows `p.second due)
  =/  receipt  (need (de:json:html q:(need data.res.older)))
  =/  late  (need (de:json:html q:(need data.res.expired)))
  =/  wire  /rwkv-expiry/(scot %da at)
  =/  woken  +:(on-arvo:(when core.older due) wire wake)
  ;:  weld
    (expect-eq !>(200) !>((status res.rounded)))
    (expect-eq !>(200) !>((status res.newer)))
    (expect-eq !>(at) !>(computed-at.stored))
    (expect-eq !>(`due) !>((wait-on cards.newer wire)))
    (expect-eq !>(409) !>((status res.older)))
    (expect-eq !>('conflict') !>((json-text receipt 'status')))
    (expect-eq !>('stale-predictions') !>((json-text receipt 'reason')))
    (expect-eq !>(`stored) !>(predictions:(saved core.older)))
    (expect-eq !>((peek-queue core.newer)) !>((peek-queue core.older)))
    (expect-eq !>(~) !>((waits cards.older)))
    (expect-eq !>(409) !>((status res.replay)))
    (expect-eq !>(409) !>((status res.expired)))
    (expect-eq !>('conflict') !>((json-text late 'status')))
    (expect-eq !>('stale-predictions') !>((json-text late 'reason')))
    (expect-eq !>(~) !>(predictions:(saved core.expired)))
    (expect-eq !>(~) !>((waits cards.expired)))
    (expect-eq !>(~) !>(predictions:(saved woken)))
    (expect-eq !>(b+%.n) !>((json-field (peek-rwkv (at-time core.older due)) 'fresh')))
  ==
::
++  test-rwkv-post-validates-query-time
  ^-  tang
  =/  core  (do rwkv-deck [%set-rwkv-config (rwkv-on 200)])
  =/  top  (head-of core)
  =/  rows  '[{"owner":"~zod","stack":"s1","item":"c1","ppm":100000}]'
  =/  old  (post-predictions core 'legacy' top rows ~ fixed-now)
  =/  stored  (need predictions:(saved core.old))
  =/  future  (json-field (peek-rwkv (when core in-one-hour)) 'now_ms')
  ?>  ?=(%n -.future)
  ;:  weld
    (expect-eq !>(200) !>((status res.old)))
    (expect-eq !>(fixed-now) !>(computed-at.stored))
    ^-  tang
    %-  zing
    %+  turn  `(list @t)`~['' '-1' '1.5' 'oops' '99999999999999999' p.future]
    |=  ms=@t
    ^-  tang
    =/  sent  (post-predictions core 'invalid' top rows `ms fixed-now)
    =/  receipt  (need (de:json:html q:(need data.res.sent)))
    ;:  weld
      (expect-eq !>(409) !>((status res.sent)))
      (expect-eq !>('invalid') !>((json-text receipt 'status')))
      (expect-eq !>('invalid-predictions') !>((json-text receipt 'reason')))
      (expect-eq !>(~) !>(predictions:(saved core.sent)))
      (expect-eq !>(~) !>((waits cards.sent)))
    ==
  ==
::
++  test-rwkv-legacy-predictions-refused
  ^-  tang
  =/  core  (do rwkv-deck [%set-rwkv-config (rwkv-on 200)])
  =/  top  (head-of core)
  =.  core  (do core (predict top ~[[%c1 .~0.1]]))
  =/  epoch  (slav %da (peek-epoch core))
  =/  rows=(map card-key @rd)  (malt ~[[[~zod %s1 %c1] .~0.9]])
  =/  old  [%rwkv-predictions top rows]
  =/  short  [seer-schema-version epoch 'old' (shax (jam old)) (shax (jam [epoch 'old' old])) old]
  =/  ignored  (on-poke:core %seer-action !>(short))
  =/  dated  (command-for core [%rwkv-predictions top (@ux fixed-now) rows])
  =/  stale  (do-command core dated)
  =/  body  (crip "idempotency-epoch={(trip (peek-epoch core))}&operation-id=old&head={(trip (decimal-text top))}&predictions=%5B%5D")
  =/  sent  (exchange core owner %'POST' '/apps/seer/actions/rwkv-predictions' ~ `(as-octs:mimes:html body))
  ;:  weld
    (expect-eq !>(~) !>(-.ignored))
    (expect-eq !>((saved core)) !>((saved +.ignored)))
    (expect-eq !>((saved core)) !>((saved (do-noun core short))))
    (expect-eq !>('stale-artifact') !>((json-text (peek-receipt stale dated) 'reason')))
    (expect-eq !>(predictions:(saved core)) !>(predictions:(saved stale)))
    (expect-eq !>(400) !>((status res.sent)))
    (expect-eq !>(predictions:(saved core)) !>(predictions:(saved core.sent)))
  ==
::
::  the poke boundary rejects bad config and scores before replacing
::  what is stored; the scry still renders afterwards
::
++  test-rwkv-rejects-invalid-input
  ^-  tang
  =/  core  rwkv-deck
  =/  cfg  (rwkv-on 200)
  =.  core  (do core [%set-rwkv-config cfg])
  =.  core  (do core (predict (head-of core) ~[[%c1 .~0.1]]))
  =/  queue  (peek-queue core)
  =/  status
    |=  act=action
    ^-  @t
    =/  cmd  (command-for core act)
    (json-text (peek-receipt (do-command core cmd) cmd) 'status')
  =/  after-nan  (do core [%set-rwkv-config cfg(target .~nan)])
  =/  after-big  (do core (predict (head-of core) ~[[%c1 .~1.25]]))
  ;:  weld
    (expect-eq !>('invalid') !>((status [%set-rwkv-config cfg(target .~nan)])))
    (expect-eq !>('invalid') !>((status [%set-rwkv-config cfg(target .~1.5)])))
    (expect-eq !>('invalid') !>((status [%set-rwkv-config cfg(min-daily 3, max-daily 2)])))
    (expect-eq !>('invalid') !>((status [%set-rwkv-config cfg(artifact-hash `(bex 256))])))
    (expect-eq !>('invalid') !>((status (predict (head-of core) ~[[%c1 .~1.25]]))))
    (expect-eq !>('invalid') !>((status (predict (head-of core) ~[[%c1 .~nan]]))))
    (expect-eq !>('conflict') !>((status (predict 5 ~[[%c1 .~0.1]]))))
    (expect-eq !>('ok') !>((status [%set-rwkv-config cfg(target .~1, min-daily 200)])))
    (expect-eq !>(n+'900000') !>((json-field (peek-rwkv after-nan) 'target_ppm')))
    (expect-eq !>(queue) !>((peek-queue after-nan)))
    (expect-eq !>(queue) !>((peek-queue after-big)))
  ==
::
::  scores belong to the pinned artifact: a new url or hash drops them,
::  a target-only change keeps them, and a batch citing another hash is
::  refused
::
++  test-rwkv-artifact-change-invalidates
  ^-  tang
  =/  core  (rwkv-answered rwkv-deck ~[%c2 %c3 %c4 %c5])
  =/  cfg  (rwkv-on 200)
  =.  core  (do core [%set-rwkv-config cfg])
  =/  sm2  (peek-queue core)
  =/  scores  (predict (head-of core) ~[[%c1 .~0.99] [%c2 .~0.99] [%c3 .~0.99] [%c4 .~0.99] [%c5 .~0.99]])
  =.  core  (do core scores)
  =/  retargeted  (do core [%set-rwkv-config cfg(target .~0.5)])
  =/  moved  (do core [%set-rwkv-config cfg(artifact-url `'https://cdn.example/n.json')])
  =/  repinned  (do core [%set-rwkv-config cfg(artifact-hash `0xbeef)])
  =/  old-pin  (command-for repinned scores)
  =/  refused  (do-command repinned old-pin)
  ;:  weld
    (expect-eq !>(`(list review)`~) !>((peek-queue core)))
    (expect-eq !>(`(list review)`~) !>((peek-queue retargeted)))
    (expect-eq !>(b+%.y) !>((json-field (peek-rwkv retargeted) 'fresh')))
    (expect-eq !>(sm2) !>((peek-queue moved)))
    (expect-eq !>(b+%.n) !>((json-field (peek-rwkv moved) 'fresh')))
    (expect-eq !>(sm2) !>((peek-queue repinned)))
    (expect-eq !>('conflict') !>((json-text (peek-receipt refused old-pin) 'status')))
    (expect-eq !>(sm2) !>((peek-queue refused)))
  ==
::
::  a deleted card's answers leave the replay, and a card recreated
::  under the same name is a new card: the replay has none of the old
::  card's answers, the old scores neither rank nor hide it, and a
::  batch made before the delete is stale
::
++  test-rwkv-replays-live-incarnations
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack one' ~])
  =/  make
    |=  [c=agent:gall name=@tas]
    (do c [%new-item ~zod ~zod %s1 name 'Card' *perm-config 'front' 'back'])
  =/  ans
    |=  [c=agent:gall name=@tas g=recall-grade]
    (do c [%answered-item ~zod %s1 name g])
  =.  core  (make (make (make core %a) %b) %c)
  =.  core  (ans (ans core %a %good) %b %easy)
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  both  (rwkv-ids core)
  =/  old-batch  (predict (head-of core) ~[[%a .~0.98] [%b .~0.98]])
  =.  core  (do core old-batch)
  =/  held  (peek-queue core)
  =.  core  (do core [%delete-item %s1 %a])
  =/  deleted  (rwkv-ids core)
  =.  core  (make core %a)
  =/  recreated  (rwkv-ids core)
  =/  queue  (peek-queue core)
  =/  fresh  (json-field (peek-rwkv core) 'fresh')
  =/  resend  (command-for core old-batch)
  =/  replayed  (json-text (peek-receipt (do-command core resend) resend) 'status')
  =.  core  (ans (ans core %a %again) %c %hard)
  ;:  weld
    (expect-eq !>(`(list review)`~[(card-in %c)]) !>(held))
    (expect-eq !>(`(list @ud)`~[0 1]) !>(both))
    (expect-eq !>(`(list @ud)`~[1]) !>(deleted))
    (expect-eq !>(`(list @ud)`~[1]) !>(recreated))
    (expect-eq !>(b+%.n) !>(fresh))
    (expect-eq !>(%.y) !>(?=(^ (find ~[(card-in %a)] queue))))
    (expect-eq !>('conflict') !>(replayed))
    (expect-eq !>(`(list @ud)`~[1 2 3]) !>((rwkv-ids core)))
  ==
::
::  three easy answers a day apart, then the card is deleted and
::  recreated: the new card has no history, so the old card's high
::  score cannot hold it out of the queue
::
++  test-rwkv-recreated-card-sheds-old-score
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack one' ~])
  =/  make=action  [%new-item ~zod ~zod %s1 %a 'Card' *perm-config 'front' 'back']
  =/  easy=action  [%answered-item ~zod %s1 %a %easy]
  =.  core  (do (do core make) [%set-rwkv-config (rwkv-on 200)])
  =.  core  (do core easy)
  =.  core  (do (at-time core (add fixed-now ~d1)) easy)
  =.  core  (do (at-time core (add fixed-now ~d2)) easy)
  =.  core  (do core (predict (head-of core) ~[[%a .~0.9827293]]))
  =.  core  (do (do core [%delete-item %s1 %a]) make)
  =.  core  (at-time core (add fixed-now (add ~d2 ~m1)))
  =/  rwkv  (peek-rwkv core)
  ;:  weld
    (expect-eq !>(`json`~) !>((json-field rwkv 'head')))
    (expect-eq !>(`(list @ud)`~) !>((rwkv-ids core)))
    (expect-eq !>(b+%.n) !>((json-field rwkv 'fresh')))
    (expect-eq !>(`(list review)`~[(card-in %a)]) !>((peek-queue core)))
  ==
::
::  +log-at: when review log row .id was answered, in a crafted log
::
++  log-at
  |=  id=@ud
  ^-  @da
  (add fixed-now (mul ~m1 +(id)))
::  +revlog-of: a review log of .rows, ids from 0, answered at +log-at
::
++  revlog-of
  |=  rows=(list [who=@p stak=@tas name=@tas kind=review-kind])
  ^-  revlog
  =|  log=revlog
  =/  id  0
  |-
  ?~  rows  log
  =/  ev=review-event
    :*  id  [who.i.rows stak.i.rows name.i.rows]  %good  kind.i.rows
        (log-at id)  (log-at id)  stak.i.rows  %default
    ==
  $(rows t.rows, id +(id), log (put:revlog-on log id ev))
::  +reviewed-at: .st with card .name of our stack .stak last reviewed .at
::
++  reviewed-at
  |=  [st=seer-state stak=@tas name=@tas at=(unit @da)]
  ^-  seer-state
  =/  stk  (~(got by stacks.st) stak)
  =/  itm  (~(got by items.stk) name)
  st(stacks (~(put by stacks.st) stak stk(items (~(put by items.stk) name itm(last-review at)))))
::  +load-state: an agent reloaded from .st, as an upgrade loads a save
::
++  load-state
  |=  st=seer-state
  ^-  agent:gall
  +:(on-load:~(. seer-agent bol) !>([%3 st]))
::  load a legacy stack without admitting its rows through a new command
::
++  load-stack
  |=  [core=agent:gall stk=stack]
  ^-  agent:gall
  =/  st  (saved core)
  (load-state st(stacks (~(put by stacks.st) name.stk stk)))
::
::  +reference-live-ids: the ids of the live revlog as the two-pass
::  replay states them: each card's run from its last %learn, kept when
::  the card is an item of one of our stacks whose last-review is the
::  run's newest answer
::
++  reference-live-ids
  |=  st=seer-state
  ^-  (list @ud)
  =/  log  (tap:revlog-on review-log.st)
  =/  runs=(map card-key [at=@da ids=(set @ud)])
    %+  roll  log
    |=  [[id=@ud ev=review-event] runs=(map card-key [at=@da ids=(set @ud)])]
    =/  run=[at=@da ids=(set @ud)]  (~(gut by runs) key.ev [*@da ~])
    =?  ids.run  ?=(%learn kind.ev)  ~
    (~(put by runs) key.ev [answered-at.ev (~(put in ids.run) id)])
  =/  heads=(list [key=card-key at=(unit @da)])
    %-  zing
    %+  turn  ~(tap by stacks.st)
    |=  [stak=@tas =stack]
    %+  turn  ~(tap by items.stack)
    |=([name=@tas =item] [[~zod stak name] last-review.item])
  =/  live=(set @ud)
    %+  roll  heads
    |=  [[key=card-key at=(unit @da)] live=(set @ud)]
    =/  run  (~(get by runs) key)
    ?~  run  live
    ?.  =(at `at.u.run)  live
    (~(uni in live) ids.u.run)
  (turn (skim log |=([id=@ud *] (~(has in live) id))) head)
::
::  Compare the complete row nouns and wire bytes to the standard JSON
::  builders, including escaped keys, equal times and decimal boundaries.
::
++  test-rwkv-revlog-json-bytes
  ^-  tang
  =/  st  (saved rwkv-deck)
  =/  stk  (~(got by stacks.st) %s1)
  =/  itm  (~(got by items.stk) %c1)
  =/  deck  (@tas 'a"b\\c')
  =/  name  (@tas 'é\0a\09\01')
  =/  last  (add ~1970.1.1 (mul ~s1 10.000.000.000))
  =.  itm  itm(name name, last-review `last)
  =.  stk  stk(name deck, items (~(put by *items) name itm), review-items ~)
  =.  stacks.st  (~(put by *(map @tas stack)) deck stk)
  =/  half  (div ~s1 2.000)
  =/  cases=(list [@ud @da @da review-kind recall-grade])
    :~  [0 ~1970.1.1 ~1970.1.1 %learn %again]
        [999 (add ~1970.1.1 (dec half)) (add ~1970.1.1 +(half)) %relearn %hard]
        [1.000 ~2000.1.1 ~2001.9.9..1.46.40 %review %good]
        [9.999 fixed-now fixed-now %manual %easy]
        [10.000 fixed-now fixed-now %review %good]
        [999.999 fixed-now fixed-now %review %hard]
        [1.000.000 fixed-now fixed-now %review %easy]
        [9.007.199.254.740.991 (sub last ~s1) last %review %easy]
    ==
  =.  review-log.st
    %+  roll  cases
    |=  [[id=@ud shown=@da at=@da kind=review-kind grade=recall-grade] log=revlog]
    (put:revlog-on log id [id [~zod deck name] grade kind shown at deck %default])
  =.  next-review-id.st  9.007.199.254.740.992
  =/  core  +:(on-load:~(. seer-agent bol) !>([%4 st]))
  =/  actual  (peek-rwkv core)
  ?>  ?=(%o -.actual)
  =/  rows
    %+  turn  (tap:revlog-on review-log.st)
    |=  [id=@ud ev=review-event]
    =,  enjs:format
    %-  pairs
    :~  ['id' (numb id)]
        ['owner' [%s (scot %p owner.key.ev)]]
        ['stack' [%s stack.key.ev]]
        ['item' [%s item.key.ev]]
        ['grade' [%s grade.ev]]
        ['kind' [%s kind.ev]]
        ['shown_at' (time shown-at.ev)]
        ['answered_at' (time answered-at.ev)]
    ==
  =/  expected=json  [%o (~(put by p.actual) 'revlog' [%a rows])]
  ;:  weld
    (expect-eq !>(expected) !>(`json`actual))
    (expect-eq !>((en:json:html expected)) !>((en:json:html actual)))
  ==
::
++  test-rwkv-prediction-ties-and-errors
  ^-  tang
  =/  core  (do (rwkv-answered rwkv-deck ~[%c2]) [%set-rwkv-config (rwkv-on 200)])
  =/  top  (head-of core)
  =/  rows  '[{"owner":"~zod","stack":"s1","item":"c1","ppm":500000},{"owner":"~zod","stack":"s1","item":"c2","ppm":500000}]'
  =/  sent  (post-predictions core 'ties' top rows ~ fixed-now)
  =/  expected=rwkv-predictions
    :-  top
    :+  pinned-artifact  fixed-now
    (malt ~[[`card-key`[~zod %s1 %c1] .~0.5] [`card-key`[~zod %s1 %c2] .~0.5]])
  =/  before  (saved core.sent)
  =/  receipt  (~(got by receipts.operating.before) [epoch.operating.before 'ties'])
  =/  bad  (post-predictions core.sent 'malformed' top '[{' ~ fixed-now)
  =/  stale  (post-predictions core.sent 'stale' +(top) rows ~ fixed-now)
  =/  conflict  (need (de:json:html q:(need data.res.stale)))
  ;:  weld
    (expect-eq !>(200) !>((status res.sent)))
    %+  expect-eq  !>((en:json:html (receipt-json:effects receipt 32.768)))
    !>(`@t`q:(need data.res.sent))
    (expect-eq !>(`expected) !>(predictions.before))
    (expect-eq !>(400) !>((status res.bad)))
    %+  expect-eq  !>((en:json:html (error-json:api 'invalid-predictions' 'predictions')))
    !>(`@t`q:(need data.res.bad))
    (expect-eq !>(before) !>((saved core.bad)))
    (expect-eq !>(409) !>((status res.stale)))
    (expect-eq !>('stale-predictions') !>((json-text conflict 'reason')))
    (expect-eq !>(`expected) !>(predictions:(saved core.stale)))
  ==
::
::  the replay keeps each card's answers from its newest %learn on, and
::  only while the card is an item of one of our stacks whose last-review
::  is its newest answer: not a card whose last-review moved on (c), a
::  deleted card (x), another ship's card, or answers before a newer
::  %learn (b); the same name in another stack is another card
::
++  test-rwkv-live-revlog-runs
  ^-  tang
  =/  core  (do (do ag [%new-stack %s1 'Stack one' ~]) [%new-stack %s2 'Stack two' ~])
  =/  make
    |=  [c=agent:gall stak=@tas name=@tas]
    (do c [%new-item ~zod ~zod stak name 'Card' *perm-config 'front' 'back'])
  =.  core  (make (make (make (make (make core %s1 %a) %s1 %b) %s1 %c) %s1 %d) %s1 %e)
  =.  core  (make core %s2 %a)
  =/  rows=(list [who=@p stak=@tas name=@tas kind=review-kind])
    :~  [~zod %s1 %a %learn]  [~zod %s1 %a %review]  [~zod %s1 %b %learn]
        [~zod %s1 %b %review]  [~zod %s1 %c %learn]  [~zod %s1 %a %review]
        [~zod %s1 %b %learn]  [~zod %s1 %e %review]  [~zod %s1 %b %relearn]
        [~zod %s1 %x %learn]  [~zod %s1 %x %review]  [~nec %s1 %a %learn]
        [~zod %s2 %a %learn]
    ==
  =/  st  (saved core)
  =.  review-log.st  (revlog-of rows)
  =.  next-review-id.st  (lent rows)
  =.  st  (reviewed-at st %s1 %a `(log-at 5))
  =.  st  (reviewed-at st %s1 %b `(log-at 8))
  =.  st  (reviewed-at st %s1 %c `(log-at 99))
  =.  st  (reviewed-at st %s1 %e `(log-at 7))
  =.  st  (reviewed-at st %s2 %a `(log-at 12))
  =/  ids  (rwkv-ids (load-state st))
  ;:  weld
    (expect-eq !>(`(list @ud)`~[0 1 5 6 7 8 12]) !>(ids))
    (expect-eq !>((reference-live-ids st)) !>(ids))
  ==
::
::  on a long log mixing learns, reviews, relearns, a deleted card and
::  another ship's cards, with some last-reviews moved on, the replay
::  keeps exactly the ids +reference-live-ids keeps
::
++  test-rwkv-live-revlog-matches-reference
  ^-  tang
  =/  names=(list @tas)  ~[%a %b %c %d %e %f]
  =/  core  (do (do ag [%new-stack %s1 'Stack one' ~]) [%new-stack %s2 'Stack two' ~])
  =.  core
    %+  roll  names
    |=  [name=@tas c=_core]
    =.  c  (do c [%new-item ~zod ~zod %s1 name 'Card' *perm-config 'front' 'back'])
    (do c [%new-item ~zod ~zod %s2 name 'Card' *perm-config 'front' 'back'])
  =/  kinds=(list review-kind)  ~[%learn %review %relearn %review]
  =/  rows=(list [who=@p stak=@tas name=@tas kind=review-kind])
    %+  turn  (gulf 0 239)
    |=  i=@ud
    =/  r  (mug i)
    :^    ?:(=(0 (mod r 17)) ~nec ~zod)
        ?:(=(0 (mod (div r 3) 3)) %s2 %s1)
      (snag (mod (div r 11) 7) (snoc names %gone))
    (snag (mod (div r 77) 4) kinds)
  =/  newest=(map [@tas @tas] @ud)
    =|  acc=(map [@tas @tas] @ud)
    =/  id  0
    =/  left  rows
    |-
    ?~  left  acc
    =?  acc  =(~zod who.i.left)  (~(put by acc) [stak.i.left name.i.left] id)
    $(left t.left, id +(id))
  =/  st  (saved core)
  =.  review-log.st  (revlog-of rows)
  =.  next-review-id.st  (lent rows)
  =.  st
    %-  ~(rep by newest)
    |=  [[[stak=@tas name=@tas] id=@ud] s=_st]
    ?.  (~(has by items:(~(got by stacks.s) stak)) name)  s
    (reviewed-at s stak name `(log-at ?:(=(0 (mod (mug stak name) 4)) 999 id)))
  =/  ids  (rwkv-ids (load-state st))
  ;:  weld
    (expect-eq !>((reference-live-ids st)) !>(ids))
    (expect-eq !>(%.y) !>(&((gth (lent ids) 0) (lth (lent ids) (lent rows)))))
  ==
::
::  the engine queries at the ship's time, the clock the revlog uses, so
::  a lagging browser clock cannot query before the newest answer
::
++  test-rwkv-scry-carries-ship-time
  ^-  tang
  =/  core  (at-time rwkv-deck in-one-hour)
  %+  expect-eq  !>((time:enjs:format in-one-hour))
  !>((json-field (peek-rwkv core) 'now_ms'))
::
::  the loader stops at fresh scores before it reads the revlog, so a
::  fresh read carries an empty one; a stale read, as after an answer,
::  carries the live revlog
::
++  test-rwkv-fresh-read-carries-no-revlog
  ^-  tang
  =/  core  rwkv-deck
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  unscored  (rwkv-ids core)
  =.  core  (do core (predict (head-of core) ~[[%c1 .~0.5]]))
  =/  fresh  (peek-rwkv core)
  =.  core  (do core [%answered-item ~zod %s1 %c2 %good])
  ;:  weld
    (expect-eq !>(~[0]) !>(unscored))
    (expect-eq !>(b+%.y) !>((json-field fresh 'fresh')))
    (expect-eq !>(a+~) !>((json-field fresh 'revlog')))
    (expect-eq !>(%n) !>(-:(json-field fresh 'head')))
    (expect-eq !>(b+%.n) !>((json-field (peek-rwkv core) 'fresh')))
    (expect-eq !>(~[0 1]) !>((rwkv-ids core)))
  ==
::
::  a page that holds the revlog's first answers reads the rest. the
::  list it is sent starts at its last answer, which comes back with
::  it, and the rows it holds before that one complete the whole list,
::  row for row. the head is cited in plain digits, as a browser writes
::  a number; it has more digits than a dotted number may run together
::
++  test-rwkv-held-page-reads-what-follows
  ^-  tang
  =/  core  (do rwkv-deck [%set-rwkv-config (rwkv-on 200)])
  =.  core  (do core [%answered-item ~zod %s1 %c2 %good])
  =/  first  (peek-rwkv core)
  =/  head  (digits (head-of core))
  =.  core  (do core [%answered-item ~zod %s1 %c3 %good])
  =.  core  (do core [%answered-item ~zod %s1 %c4 %good])
  =/  whole  (peek-rwkv core)
  =/  rest  (peek-rwkv-held core '2' head)
  =/  held  (scag 1 (json-rows first 'revlog'))
  ;:  weld
    (expect-eq !>(~[0 1]) !>((ids-in first)))
    (expect-eq !>(n+'0') !>((json-field first 'revlog_base')))
    (expect-eq !>(n+'2') !>((json-field first 'revlog_count')))
    (expect-eq !>(%.y) !>((gth (met 3 head) 3)))
    (expect-eq !>(n+'1') !>((json-field rest 'revlog_base')))
    (expect-eq !>(n+'4') !>((json-field rest 'revlog_count')))
    (expect-eq !>(~[1 2 3]) !>((ids-in rest)))
    %+  expect-eq  !>((json-rows whole 'revlog'))
    !>((weld held (json-rows rest 'revlog')))
    (expect-eq !>((json-field whole 'head')) !>((json-field rest 'head')))
  ==
::
::  a page in step with nothing new is sent its last answer alone. a
::  page whose answers are no longer how the revlog starts is sent the
::  whole list: a card it holds an answer of was deleted, though the
::  list is longer than what it holds; or it cites more answers than
::  there are, even by the list's own head, another head, or none
::
++  test-rwkv-held-page-out-of-step-reads-it-all
  ^-  tang
  =/  core  (do rwkv-deck [%set-rwkv-config (rwkv-on 200)])
  =.  core  (do core [%answered-item ~zod %s1 %c2 %good])
  =.  core  (do core [%answered-item ~zod %s1 %c3 %good])
  =/  head  (digits (head-of core))
  =/  kept  (peek-rwkv-held core '3' head)
  =.  core  (do core [%delete-item %s1 %c1])
  =.  core  (do core [%answered-item ~zod %s1 %c4 %good])
  =.  core  (do core [%answered-item ~zod %s1 %c5 %good])
  =/  whole  (peek-rwkv core)
  =/  all
    |=  reply=json
    ^-  tang
    ;:  weld
      (expect-eq !>(n+'0') !>((json-field reply 'revlog_base')))
      (expect-eq !>((json-field whole 'revlog')) !>((json-field reply 'revlog')))
    ==
  ;:  weld
    (expect-eq !>(n+'2') !>((json-field kept 'revlog_base')))
    (expect-eq !>(~[2]) !>((ids-in kept)))
    (expect-eq !>(~[1 2 3 4]) !>((ids-in whole)))
    (all (peek-rwkv-held core '3' head))
    (all (peek-rwkv-held core '5' head))
    (all (peek-rwkv-held core '5' (digits (head-of core))))
    (all (peek-rwkv-held core '4' '7'))
    (all (peek-rwkv-held core '0' head))
  ==
::
::  the two numbers come from a URL. text that is not plain digits
::  reads as a page that holds nothing, and never crashes the read. a
::  fresh reply carries no rows on this path either
::
++  test-rwkv-held-page-path-is-untrusted
  ^-  tang
  =/  core  (do rwkv-deck [%set-rwkv-config (rwkv-on 200)])
  =.  core  (do core [%answered-item ~zod %s1 %c2 %good])
  =/  whole  (peek-rwkv core)
  =/  head  (digits (head-of core))
  =/  long  (crip (reap 400 '9'))
  =/  odd=(list [@t @t])
    :~  ['x' head]  ['2' 'x']  ['' head]  ['2' '']  ['1.000' head]
        ['2' '~zod']  [long head]  ['2' long]  ['-1' head]
    ==
  =/  scored  (do core (predict (head-of core) ~[[%c1 .~0.5] [%c2 .~0.5]]))
  =/  fresh  (peek-rwkv-held scored '2' head)
  ;:  weld
    ^-  tang
    %-  zing
    %+  turn  odd
    |=  [have=@t top=@t]
    =/  reply  (peek-rwkv-held core have top)
    ;:  weld
      (expect-eq !>(n+'0') !>((json-field reply 'revlog_base')))
      (expect-eq !>((json-field whole 'revlog')) !>((json-field reply 'revlog')))
    ==
    (expect-eq !>(b+%.y) !>((json-field fresh 'fresh')))
    (expect-eq !>(a+~) !>((json-field fresh 'revlog')))
    (expect-eq !>(n+'2') !>((json-field fresh 'revlog_count')))
  ==
::
::  sm-2: box walks the fixed intervals on %good and resets on %again.
::
++  test-sm2-scheduling
  ^-  tang
  =/  core  (deck-with-cards 'Stack one' ~[%c1])
  =/  step
    |=  [c=agent:gall g=recall-grade box=@ interval=@dr]
    ^-  [tang agent:gall]
    =^  cards  c  (run c [%answered-item ~zod %s1 %c1 g])
    =/  learned  learn:(~(got by items:(need (peek-stack c %s1))) %c1)
    =/  due  (add fixed-now interval)
    =/  wire=path  /review-schedule/s1/c1/(scot %da due)
    :_  c
    ;:  weld
      (expect-eq !>([box interval]) !>([box interval]:learned))
      (expect-eq !>(~[[wire due]]) !>((review-timers cards)))
    ==
  =/  easy  -:(step core %easy 2 ~d1)
  =^  first   core  (step core %good 1 ~m15)
  =^  second  core  (step core %good 2 ~d1)
  =/  reset  -:(step core %again 0 ~s5)
  =^  third  core  (step core %good 3 ~d6)
  :(weld easy first second reset third -:(step core %again 0 ~s5))
::
::  The fourth Good multiplies six days by 2.5. Vary the bowl entropy
::  deterministically: the resulting dates must spread around day 15.
::
++  test-sm2-fuzz-spans-both-sides-of-the-interval
  ^-  tang
  =/  core  (deck-with-cards 'Stack' ~[%c1])
  =/  good=action  [%answered-item ~zod %s1 %c1 %good]
  =.  core  (do (do (do core good) good) good)
  =/  intervals
    %+  turn  (gulf 1 32)
    |=  seed=@ud
    ^-  @dr
    =/  done  (do ~(. core %*(. bol eny (shax seed))) good)
    interval.learn:(~(got by items:(need (peek-stack done %s1))) %c1)
  ;:  weld
    %+  expect-eq  !>(%.y)
    !>((levy intervals |=(d=@dr &((gte d (add ~d13 ~h12)) (lte d (add ~d16 ~h12))))))
    (expect-eq !>(%.y) !>((lien intervals |=(d=@dr (lth d ~d14)))))
    (expect-eq !>(%.y) !>((lien intervals |=(d=@dr (gth d ~d16)))))
  ==
::
::  from box two on, sm-2 moves ease by the grade and keeps it within
::  [1.3, 5.0]: easy at 4.95 stops at 5.0, again at 1.4 and hard at
::  1.35 stop at 1.3; below box two the grade leaves ease alone
::
++  test-sm2-ease-stays-in-bounds
  ^-  tang
  =/  core  (deck-with-cards 'Stack one' ~[%c1])
  =/  ease-after
    |=  [from=learn grade=recall-grade]
    ^-  @rs
    =/  st  (saved core)
    =/  stk  (~(got by stacks.st) %s1)
    =/  itm  (~(got by items.stk) %c1)
    =.  stacks.st  (~(put by stacks.st) %s1 stk(items (~(put by items.stk) %c1 itm(learn from))))
    =/  primed  +:(on-load:~(. seer-agent bol) !>([%3 st]))
    =/  done  (do primed [%answered-item ~zod %s1 %c1 grade])
    ease.learn:(~(got by items:(need (peek-stack done %s1))) %c1)
  ;:  weld
    (expect-eq !>(.5.0) !>((ease-after [.4.95 ~d6 3] %easy)))
    (expect-eq !>(.5.0) !>((ease-after [.5.0 ~d6 3] %easy)))
    (expect-eq !>(.1.3) !>((ease-after [.1.4 ~d6 3] %again)))
    (expect-eq !>(.1.3) !>((ease-after [.1.35 ~d6 3] %hard)))
    (expect-eq !>((add:rs .2.5 .0.15)) !>((ease-after [.2.5 ~d1 2] %easy)))
    (expect-eq !>(.2.5) !>((ease-after [.2.5 ~d1 2] %good)))
    (expect-eq !>(.2.5) !>((ease-after [.2.5 ~m15 1] %easy)))
  ==
::
::  an early second answer supersedes the first answer's timer: the
::  older wake leaves the card out of the sm-2 queue; the newer one
::  admits it
::
++  test-sm2-superseded-wake-ignored
  ^-  tang
  =/  core  (deck-with-cards 'Stack one' ~[%c1])
  =.  core  (do core [%answered-item ~zod %s1 %c1 %good])
  =/  first=wire  /review-schedule/s1/c1/(scot %da (add fixed-now ~m15))
  =/  later  (add fixed-now ~m1)
  =.  core  (at-time core later)
  =.  core  (do core [%answered-item ~zod %s1 %c1 %good])
  =/  second=wire  /review-schedule/s1/c1/(scot %da (add later ~d1))
  =/  stale  +:(on-arvo:core first wake)
  =/  due  +:(on-arvo:core second wake)
  ;:  weld
    (expect-eq !>(`(list review)`~) !>((peek-queue core)))
    (expect-eq !>(`(list review)`~) !>((peek-queue stale)))
    (expect-eq !>(`(list review)`~[(card-in %c1)]) !>((peek-queue due)))
  ==
::
++  test-sm2-reload-recovers-missed-wake
  ^-  tang
  =/  core  (do navigation [%new-item ~zod ~zod %s1 %c2 'B' *perm-config 'b' 'answer'])
  =/  queue  (peek-queue core)
  =^  cards  core  (run core [%answered-item ~zod %s1 %c1 %good])
  =/  due  at:(snag 0 (review-timers cards))
  =/  early  (at-time core (sub due ~s1))
  =/  later  ~(. seer-agent %*(. bol now (add due ~s1)))
  =^  restored  later  (on-load:later on-save:early)
  =/  again  later
  =^  repeated  again  (on-load:again on-save:later)
  =/  stk  (need (peek-stack later %s1))
  =/  before  operating:(saved early)
  =/  after  operating:(saved later)
  =/  card-key=entity-key  [%card ~zod %s1 %c1]
  =/  stack-key=entity-key  [%stack ~zod %root %s1]
  =/  advanced
    |=  key=entity-key
    =/  old  (~(got by versions.before) key)
    =/  new  (~(got by versions.after) key)
    (gth review-revision.new review-revision.old)
  =/  summary  (~(got by read-summaries.after) card-key)
  =/  all  (~(got by read-indexes.after) [%card ~ ~ ~ ~])
  =/  scoped  (~(got by read-indexes.after) [%card `~zod `%s1 ~ ~])
  ;:  weld
    (expect-eq !>(~[(card-in %c2)]) !>((peek-queue early)))
    (expect-eq !>(%.y) !>((advanced card-key)))
    (expect-eq !>(%.y) !>((advanced stack-key)))
    (expect-eq !>(%.y) !>(queued.summary))
    (expect-eq !>((lent queue)) !>(queued.all))
    (expect-eq !>((lent queue)) !>(queued.scoped))
    (expect-eq !>(queue) !>((peek-queue later)))
    (expect-eq !>(items.stk) !>(review-items.stk))
    (expect-queue-facts (peek-queue early) restored later)
    (expect-eq !>(queue) !>((peek-queue again)))
    (expect-eq !>((saved later)) !>((saved again)))
    (expect-eq !>([~ ~]) !>((feed-facts repeated)))
    (expect-eq !>(~) !>((review-timers (weld restored repeated))))
  ==
::
++  test-sm2-wake-keeps-the-shown-card-first
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c1 'A' *perm-config 'a' 'answer'])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c2 'B' *perm-config 'b' 'answer'])
  =/  order  (peek-queue core)
  =/  returning  (snag 0 order)
  =/  reading  (snag 1 order)
  =^  cards  core  (run core [%answered-item ~zod %s1 item.returning %again])
  =/  alarm  (snag 0 (review-timers cards))
  =/  unshown  +:(on-arvo:(at-time core at.alarm) wire.alarm wake)
  =.  core  +:(show core)
  =/  revision  (head-revision-of core)
  =.  core  +:(on-arvo:(at-time core at.alarm) wire.alarm wake)
  =/  sent  (answer-form core 'after-wake' reading 'good' `revision)
  ?.  =(200 (status res.sent))  (expect-eq !>(200) !>((status res.sent)))
  =/  event  (need (get:revlog-on review-log:(saved core.sent) next-review-id:(saved core)))
  ;:  weld
    (expect-eq !>(order) !>((peek-queue unshown)))
    (expect-eq !>(`(list review)`~[reading returning]) !>((peek-queue core)))
    (expect-eq !>(revision) !>((head-revision-of core)))
    (expect-eq !>([reading %good fixed-now]) !>([key.event grade.event shown-at.event]))
    (expect-eq !>(`(list review)`~[returning]) !>((peek-queue core.sent)))
  ==
::
++  test-card-direction
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c1 'Title' *perm-config 'مرحبا' 'Hello'])
  =/  page  -:(show core)
  =/  html  (trip q:(need data.page))
  ;:  weld
    (expect-eq !>(%.y) !>(?=(^ (find "dir=\"auto\">Title" html))))
    (expect-eq !>(%.y) !>(?=(^ (find "dir=\"auto\">مرحبا" html))))
    (expect-eq !>(%.y) !>(?=(^ (find "dir=\"auto\">Hello" html))))
  ==
::
++  test-stack-count-labels
  ^-  tang
  =/  render
    |=  [core=agent:gall page=page:index]
    =/  st  (saved core)
    %-  en-xml:html
    %:  render:index
      ~zod  fixed-now  ~  ~  stacks.st  stack-subs.st  ~  ~  ~  *evidence-state  ~  ~  ~  (peek-queue core)  ~
      page  ~  ~  ~  ~  ~  ~  ~  *agent-state  *learning-state  ~  %.n
    ==
  =/  check
    |=  [body=tape text=tape]
    ^-  tang
    ?^  (find text body)  ~
    [leaf+"Missing count: {text}" ~]
  =/  one  core:followed-head
  =/  library  (render one [%stacks ~])
  =/  shared  (render one [%subscriptions ~])
  =/  two  (do one [%new-item ~zod ~zod %shared %extra 'Extra' *perm-config 'front' 'back'])
  =.  two  (do two [%new-stack %empty 'Empty' ~])
  =/  rows  (render two [%stacks ~])
  =/  review  -:(show one)
  ;:  weld
    (check library "data-ink=\"moss\"")
    (check library ">Review 1<")
    (expect-eq !>(%.n) !>(?=(^ (find "1 due<" library))))
    (check library ">1 card<")
    (check shared "data-ink=\"indigo\"")
    (check shared ">1 due<")
    (check shared ">1 card<")
    (check (render one [%stack ~zod %shared]) ">1 card<")
    (check (render one [%stack-browse ~nec %shared 'base' '' '' '']) ">from ~nec<")
    (check rows ">0 cards<")
    (check rows ">2 cards<")
    (check (render ag [%subscriptions ~]) ">Follow a public stack by ship and stack ID.<")
    (check (trip q:(need data.review)) ">· 1 left<")
  ==
::
++  test-review-interval-previews
  ^-  tang
  =/  previews
    |=  [box=@ loader=?]
    ^-  (list @t)
    =/  row  (create-item:effects ~zod fixed-now [%new-item ~zod ~zod %s1 %c1 'Time' *perm-config 'Front' 'Back'])
    =/  items  (malt ~[[%c1 row(box.learn box)]])
    =/  parent  (create-stack:effects [~zod 'Notes' %s1 %none fixed-now fixed-now] items)
    =/  html
      %-  en-xml:html
      %:  render:index
        ~zod  fixed-now  ~  ~  (malt ~[[%s1 parent]])  ~  ~  ~  ~  *evidence-state  ~  ~  ~  ~[[~zod %s1 %c1]]  `'revision'
        [%review ~]  ~  ~  ~  ~  ~  ~  ~  *agent-state  *learning-state  ~  loader
      ==
    =/  tag  "class=\"interval\">"
    |-  ^-  (list @t)
    =/  at  (find tag html)
    ?~  at  ~
    =/  rest  (slag (add u.at (lent tag)) html)
    :-  (crip (scag (need (find "<" rest)) rest))
    $(html rest)
  ;:  weld
    (expect-eq !>(~['5 sec' '15 min' '15 min' '1 day']) !>((previews 0 %.n)))
    (expect-eq !>(~['5 sec' '6 days' '6 days' '6 days']) !>((previews 2 %.n)))
    (expect-eq !>(~['5 sec']) !>((previews 3 %.n)))
    (expect-eq !>(~['5 sec']) !>((previews 7 %.n)))
    (expect-eq !>(~) !>((previews 0 %.y)))
  ==
::
++  test-review-count-is-decimal
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %sample 'Card' *perm-config 'front' 'back'])
  =/  st  (saved core)
  =/  parent  (~(got by stacks.st) %s1)
  =/  sample  (~(got by items.parent) %sample)
  =/  due=(map @tas item)
    %-  malt
    %+  turn  (gulf 0 999)
    |=  n=@ud
    =/  id  (@tas (cat 3 'c' (scot %ud n)))
    [id sample(name id)]
  =.  stacks.st  (~(put by stacks.st) %s1 parent(items due, review-items due))
  =/  page  -:(show (load-state st))
  =/  html  (trip q:(need data.page))
  =/  tag  "data-remaining=\""
  =/  rest  (slag (add (need (find tag html)) (lent tag)) html)
  (expect-eq !>('1000') !>((crip (scag (need (find "\"" rest)) rest))))
::
::  an answer tells /seer-primary the queue it leaves, as a set, and
::  /seertile its length, as /x/review reports it. A new tile watcher
::  gets the same count privately. Neither feed has child paths.
::
++  test-review-facts-carry-the-queue
  ^-  tang
  =/  core  rwkv-deck
  =^  cards  core  (run core [%answered-item ~zod %s1 %c2 %good])
  =/  queue  (peek-queue core)
  =/  tile  (pairs:enjs:format ~[review+(numb:enjs:format (lent queue))])
  =/  facts  (feed-facts cards)
  =/  initial
    %+  skim  -:(on-watch:core /seertile)
    |=(c=card:agent:gall ?=([%give %fact * %json *] c))
  ?>  ?=([[%give %fact * %json *] ~] initial)
  ;:  weld
    (expect-eq !>(`(list review)`~[(card-in %c3) (card-in %c4) (card-in %c5)]) !>((sort queue aor)))
    (expect-eq !>(`(list (set review))`~[(silt queue)]) !>(sets.facts))
    (expect-eq !>(`(list json)`~[tile]) !>(counts.facts))
    (expect-eq !>(~) !>(paths.p.i.initial))
    (expect-eq !>(tile) q.cage.p.i.initial)
    (expect-fail |.((on-watch:core /seertile/extra)))
    (expect-fail |.((on-watch:core /seer-primary/extra)))
  ==
::
::  Each answer appends one ordered review event; SM-2 state is unchanged.
::
++  test-review-log-records-answers
  ^-  tang
  =/  core  (deck-with-cards 'Stack one' ~[%c1])
  =.  core  (do core [%review-stack ~zod %s1])
  =.  core  +:(send core owner %'GET' '/apps/seer/review' ~ ~)
  =.  core  (at-time core in-one-hour)
  =/  ans
    |=  [c=agent:gall g=recall-grade]
    (do c [%answered-item ~zod %s1 %c1 g])
  =.  core  (ans core %good)
  =/  l1=learn
    learn:(~(got by items:(need (peek-stack core %s1))) %c1)
  =.  core  (ans core %again)
  =.  core  (ans core %good)
  =/  l3=learn
    learn:(~(got by items:(need (peek-stack core %s1))) %c1)
  =/  log  (need ((soft (list (pair @ud review-event))) (peek-noun core /x/revlog)))
  =/  key=card-key  [~zod %s1 %c1]
  =/  expected=(list review-event)
    :~  [0 key %good %learn fixed-now in-one-hour %s1 %default]
        [1 key %again %review in-one-hour in-one-hour %s1 %default]
        [2 key %good %relearn in-one-hour in-one-hour %s1 %default]
    ==
  ;:  weld
    %+  expect-eq  !>(`(list @ud)`~[0 1 2])
    !>((turn log |=(p=(pair @ud review-event) p.p)))
    (expect-eq !>(expected) !>((turn log |=(p=(pair @ud review-event) q.p))))
    (expect-eq !>(1) !>(`@`box.l1))
    (expect-eq !>(~m15) !>(`@dr`interval.l1))
    (expect-eq !>(1) !>(`@`box.l3))
    (expect-eq !>(~m15) !>(`@dr`interval.l3))
  ==
::
::  a grade form names one of the four grades; any other value is a bad
::  form, so nothing is logged and the card stays due
::
++  test-unknown-grade-grades-nothing
  ^-  tang
  =/  core  rwkv-deck
  =/  queue  (peek-queue core)
  =/  sent  (plain-answer core 'bogus' (card-in %c2) 'bogus')
  =/  graded  (plain-answer core 'good' (card-in %c2) 'good')
  ;:  weld
    (expect-eq !>(next-review-id:(saved core)) !>(next-review-id:(saved core.sent)))
    (expect-eq !>(queue) !>((peek-queue core.sent)))
    (expect-eq !>(+(next-review-id:(saved core))) !>(next-review-id:(saved core.graded)))
  ==
::
::  A copy starts its own review history unless the learner keeps it.
::
++  test-copy-stack-resets-learning-unless-kept
  ^-  tang
  =/  peer  shared-peer
  =.  peer  (do peer [%new-item ~nec ~nec %shared %c1 'Card' *perm-config 'front' 'back'])
  =/  fresh  (~(got by items:(need (peek-stack peer %shared))) %c1)
  =.  peer  (do peer [%answered-item ~nec %shared %c1 %good])
  =.  peer  (do peer [%answered-item ~nec %shared %c1 %good])
  =.  peer  (do peer [%raise-item ~nec %shared %c1])
  =/  source  (need (peek-stack peer %shared))
  =/  learned  (~(got by items.source) %c1)
  =/  core  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(source)])
  =/  kept  (do core [%copy-stack ~nec %shared %.y])
  =/  reset  (do core [%copy-stack ~nec %shared %.n])
  =/  kept-stack  (need (peek-stack kept %shared))
  =/  kept-item  (~(got by items.kept-stack) %c1)
  =/  reset-stack  (need (peek-stack reset %shared))
  =/  reset-item  (~(got by items.reset-stack) %c1)
  ?>  ?=(%.y -.info.kept-stack)
  ;:  weld
    (expect-eq !>(2) !>(`@`box.learn.learned))
    (expect-eq !>(%.y) !>(?=(^ last-review.learned)))
    (expect-eq !>(~zod) !>(owner.p.info.kept-stack))
    (expect-eq !>(learned(author.content ~zod)) !>(kept-item))
    (expect-eq !>(fresh(author.content ~zod)) !>(reset-item))
    (expect-eq !>(kept-item) !>((~(got by review-items.kept-stack) %c1)))
    (expect-eq !>(reset-item) !>((~(got by review-items.reset-stack) %c1)))
    (expect-eq !>(.2.5) !>(ease.learn.reset-item))
    (expect-eq !>(~s0) !>(`@dr`interval.learn.reset-item))
    (expect-eq !>(0) !>(`@`box.learn.reset-item))
    (expect-eq !>(~) !>(last-review.reset-item))
  ==
::
++  test-copy-stack-grades-the-local-head
  ^-  tang
  =/  source  (need (peek-stack stack-feed-peer %shared))
  =/  row  (~(got by items.source) %c1)
  =.  review-items.source  (~(del by review-items.source) %c2)
  =/  core  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(source)])
  =/  stray  source(review-items (~(put by review-items.source) %gone row(name %gone)))
  =/  extra  (follow-stack core stray)
  =/  check
    |=  keep=?
    ^-  tang
    =/  local  (do core [%copy-stack ~nec %shared keep])
    =/  queued  (peek-queue local)
    =/  sent  (answer-form local 'local' (snag 0 queued) 'good' `(head-revision-of local))
    =/  after  (need (peek-stack core.sent %shared))
    =/  graded  (~(got by items.after) %c1)
    ;:  weld
      (expect-eq !>(`(list review)`~[[~zod %shared %c1]]) !>(queued))
      (expect-eq !>(queued) !>((peek-queue (do extra [%copy-stack ~nec %shared keep]))))
      (expect-eq !>(200) !>((status res.sent)))
      (expect-eq !>(`fixed-now) !>(last-review.graded))
      (expect-eq !>(1) !>(`@`box.learn.graded))
      (expect-eq !>(~) !>((peek-queue core.sent)))
      (expect-eq !>(1) !>((lent (review-timers cards.sent))))
      (expect-eq !>(0) !>((copies cards.sent)))
      (expect-eq !>(source) !>((followed core.sent)))
    ==
  (weld (check %.y) (check %.n))
::
++  test-reload-grades-a-legacy-copy-locally
  ^-  tang
  =/  source  (need (peek-stack stack-feed-peer %shared))
  =.  review-items.source  (~(del by review-items.source) %c2)
  =/  core  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(source)])
  =.  core  (do core [%copy-stack ~nec %shared %.y])
  =/  stk  (need (peek-stack core %shared))
  =/  st  (saved core)
  =.  stacks.st  (~(put by stacks.st) %shared stk(review-items review-items.source))
  =.  core  +:(on-load:ag !>([%4 st]))
  =/  queued  (peek-queue core)
  =/  sent  (answer-form core 'legacy' (snag 0 queued) 'good' `(head-revision-of core))
  =/  after  (need (peek-stack core.sent %shared))
  ;:  weld
    (expect-eq !>(`(list review)`~[[~zod %shared %c1]]) !>(queued))
    (expect-eq !>(200) !>((status res.sent)))
    (expect-eq !>(`fixed-now) !>(last-review:(~(got by items.after) %c1)))
    (expect-eq !>(~) !>((peek-queue core.sent)))
    (expect-eq !>(1) !>((lent (review-timers cards.sent))))
    (expect-eq !>(0) !>((copies cards.sent)))
    (expect-eq !>(source) !>((followed core.sent)))
  ==
::
++  test-copy-stack-keeps-local-learning-on-redacted-snapshot
  ^-  tang
  =/  wire  /import/~nec/shared
  =/  core  +:(on-agent:ag wire [%fact (stack-feed-watch stack-feed-peer ~zod)])
  =/  copy=action  [%copy-stack ~nec %shared %.y]
  =.  core  (do core copy)
  =.  core  (do core [%review-stack ~zod %shared])
  =.  core  (do core [%answered-item ~zod %shared %c1 %good])
  =/  before  (need (peek-stack core %shared))
  =/  graded  (~(got by items.before) %c1)
  =/  peer  (do stack-feed-peer [%edit-item ~nec %shared %c2 'B' *perm-config 'updated' 'back'])
  =.  peer  (do peer [%answered-item ~nec %shared %c1 %easy])
  =.  core  +:(on-agent:core wire [%fact (stack-feed-watch peer ~zod)])
  =/  kept  (need (peek-stack (do core copy) %shared))
  =/  queued  (~(got by items.kept) %c2)
  =.  core  +:(on-agent:core wire [%fact (stack-feed-watch peer ~nec)])
  =/  full  (need (peek-stack (do core copy) %shared))
  =/  publisher  (~(got by items:(need (peek-stack peer %shared))) %c1)
  ;:  weld
    (expect-eq !>(`fixed-now) !>(last-review.graded))
    (expect-eq !>(graded) !>((~(got by items.kept) %c1)))
    (expect-eq !>('updated') !>((front-of kept %c2)))
    (expect-eq !>(~zod) !>(author.content.queued))
    (expect-eq !>((my ~[[%c2 queued]])) !>(review-items.kept))
    (expect-eq !>(publisher(author.content ~zod)) !>((~(got by items.full) %c1)))
  ==
::
::  Copy again from the browser while our graded card is waiting for
::  its timer. The publisher has that card due and our queued card off.
::
++  test-copy-stack-merges-local-progress
  ^-  tang
  =/  core  (do ag [%new-stack %shared 'Local' ~])
  =/  add-card
    |=  [c=agent:gall who=@p id=@tas text=@t]
    (do c [%new-item who who %shared id 'Card' *perm-config text 'back'])
  =.  core  (add-card core ~zod %mine 'only here')
  =.  core  (add-card core ~zod %graded 'old')
  =.  core  (add-card core ~zod %queued 'queued')
  =^  cards  core  (run core [%answered-item ~zod %shared %graded %good])
  =/  timers  (review-timers cards)
  ?>  ?=([* ~] timers)
  =/  before  (need (peek-stack core %shared))
  =/  graded  (~(got by items.before) %graded)
  =/  peer  shared-peer
  =.  peer  (add-card peer ~nec %graded 'updated')
  =.  peer  (add-card peer ~nec %queued 'updated while due')
  =.  peer  (do peer [%answered-item ~nec %shared %queued %good])
  =.  peer  (add-card peer ~nec %new 'only there')
  =/  source  (need (peek-stack peer %shared))
  =.  core  +:(on-agent:core /import/~nec/shared [%fact %seer-stack !>(source)])
  =.  core  (do core [%copy-stack ~nec %shared %.n])
  =/  first  (need (peek-stack core %shared))
  =/  body
    (crip "owner=~nec&stack=shared&idempotency-epoch={(trip (peek-epoch core))}&operation-id=copy-again")
  =/  sent  (exchange core owner %'POST' '/apps/seer/actions/copy-stack' ~ `[(met 3 body) body])
  =.  core  (agent-via core.sent bol)
  =/  cmd  (make-command (slav %da (peek-epoch core)) 'copy-again' [%copy-stack ~nec %shared %.n])
  =/  again  (need (peek-stack core %shared))
  =/  copied  (~(got by items.again) %graded)
  =/  due  (need (peek-stack +:(on-arvo:core wire.i.timers wake) %shared))
  =/  kept  (need (peek-stack (do core [%copy-stack ~nec %shared %.y]) %shared))
  =/  mine  (~(get by items.before) %mine)
  ;:  weld
    (expect-eq !>(mine) !>((~(get by items.first) %mine)))
    (expect-eq !>('only there') !>((front-of first %new)))
    (expect-eq !>('ok') !>((json-text (peek-receipt core cmd) 'status')))
    (expect-eq !>('updated') !>((front-of again %graded)))
    (expect-eq !>(learn.graded) !>(learn.copied))
    (expect-eq !>(last-review.graded) !>(last-review.copied))
    (expect-eq !>(items.first) !>(items.again))
    (expect-eq !>(review-items.first) !>(review-items.again))
    (expect-eq !>(mine) !>((~(get by review-items.again) %mine)))
    (expect-eq !>(%.y) !>((~(has by review-items.again) %new)))
    (expect-eq !>(%.n) !>((~(has by review-items.again) %graded)))
    (expect-eq !>(%.y) !>((~(has by review-items.again) %queued)))
    (expect-eq !>('updated while due') !>((front-of again %queued)))
    (expect-eq !>((~(got by items.again) %queued)) !>((~(got by review-items.again) %queued)))
    (expect-eq !>(%.y) !>((~(has by review-items.due) %graded)))
    (expect-eq !>(mine) !>((~(get by items.kept) %mine)))
    (expect-eq !>(mine) !>((~(get by review-items.kept) %mine)))
    (expect-eq !>(%.n) !>((~(has by review-items.kept) %queued)))
    (expect-eq !>(%.y) !>((~(has by review-items.kept) %graded)))
    %+  expect-eq  !>(learn:(~(got by items.source) %queued))
    !>(learn:(~(got by items.kept) %queued))
  ==
::
++  test-provider-form-selection
  ^-  tang
  =/  both  (connect (connect ag %codex) %claude)
  =/  post
    |=  [core=agent:gall route=@t fields=@t]
    =/  url  (cat 3 '/apps/seer/actions/' route)
    =/  body  (crip "idempotency-epoch={(trip (peek-epoch core))}&operation-id=submit{(trip fields)}")
    (exchange core owner %'POST' url ~ `(as-octs:mimes:html body))
  =/  remaining
    |=  fields=@t
    =/  sent  (post both 'request-logout' fields)
    =/  kept  (peek-accounts core.sent)
    [(~(has by kept) %codex) (~(has by kept) %claude)]
  =/  login  (post ag 'request-login' '&provider=other')
  =/  refresh  (post both 'refresh-catalog' '&provider=other')
  =/  fixture  (~(got by accounts:(saved both)) %codex)
  =/  pasted  (post ag 'import-account' (cat 3 '&credentials=' access.fixture))
  ;:  weld
    (expect-eq !>([%.n %.y]) !>((remaining '&provider=codex')))
    (expect-eq !>([%.y %.n]) !>((remaining '&provider=claude')))
    (expect-eq !>([%.y %.y]) !>((remaining '')))
    (expect-eq !>([%.y %.y]) !>((remaining '&provider=other')))
    (expect-eq !>(0) !>((lent (requests cards.login))))
    (expect-eq !>(0) !>((lent (requests cards.refresh))))
    (expect-eq !>(0) !>(~(wyt by (peek-accounts core.pasted))))
  ==
::
::  A catalog response replaces one provider's models; an empty response
::  withdraws nothing, and a signed-out provider cannot be refreshed.
::
++  test-catalog-replaces-only-its-provider
  ^-  tang
  =/  core  (connect ag %codex)
  =.  core  (connect core %claude)
  =/  both  models:(peek-ai core)
  =^  cards  core  (run core [%refresh-catalog %codex])
  =/  catalog  (need (wire-headed cards %seer-catalog))
  =^  ignored  core  (on-arvo:core catalog (finished 200 ~ (catalog-body 'gpt-5-mini' 'GPT-5 mini')))
  =/  replaced  models:(peek-ai core)
  =^  again  core  (run core [%refresh-catalog %codex])
  =^  ignored  core  (on-arvo:core (need (wire-headed again %seer-catalog)) (finished 200 ~ '{"data":[]}'))
  =/  after-empty  models:(peek-ai core)
  =/  signed-out  (do-noun core [%clear-account %codex])
  =/  refused  (command-for signed-out [%refresh-catalog %codex])
  =.  signed-out  (do-command signed-out refused)
  =/  mini  (~(got by replaced) %codex-gpt-5-mini)
  ;:  weld
    (expect-eq !>(%.y) !>((~(has by both) %codex-test)))
    (expect-eq !>(%.y) !>((~(has by both) %claude-test)))
    (expect-eq !>(%.n) !>((~(has by replaced) %codex-test)))
    (expect-eq !>(%.y) !>((~(has by replaced) %claude-test)))
    (expect-eq !>(%smol) !>(role.mini))
    (expect-eq !>('openai-codex/gpt-5-mini') !>(selector.mini))
    (expect-eq !>('GPT-5 mini') !>(label.mini))
    (expect-eq !>('catalog') !>(origin.mini))
    (expect-eq !>(replaced) !>(after-empty))
    (expect-eq !>('blocked') !>((json-text (peek-receipt signed-out refused) 'status')))
    (expect-eq !>('sign-in-required') !>((json-text (peek-receipt signed-out refused) 'reason')))
    (expect-eq !>(%.n) !>((~(has by (peek-accounts signed-out)) %codex)))
    (expect-eq !>(%.y) !>((~(has by (peek-accounts signed-out)) %claude)))
    (expect-eq !>(replaced) !>(models:(peek-ai signed-out)))
  ==
::
++  test-catalog-failure-receipts
  ^-  tang
  =/  core  (connect ag %codex)
  =^  cards  core  (run core [%refresh-catalog %codex])
  =/  wire  (need (wire-headed cards %seer-catalog))
  =/  before  (saved core)
  =/  active  (~(got by catalog-active.before) %codex)
  =/  timer  /seer-catalog-deadline/codex/(scot %ud serial.active)
  =/  check
    |=  [at=@da route=path reply=sign-arvo reason=@tas cancel=?]
    ^-  tang
    =.  core  (when core at)
    =^  moves  core  (on-arvo:core route reply)
    =/  after  (saved core)
    =/  failures
      %+  skim  ~(val by receipts.operating.after)
      |=  r=operation-receipt
      ?&(=(%refresh-catalog action.r) =(%system authority.r))
    ?>  ?=([* ~] failures)
    =/  receipt  i.failures
    =.  core  +:(on-arvo:core wire (finished 200 ~ (catalog-body 'late' 'Late')))
    =.  core  +:(on-arvo:core timer wake)
    ;:  weld
      (expect-eq !>([%blocked reason %none `serial.active at]) !>([status reason effect attempt at]:receipt))
      (expect-eq !>(%.y) !>(?=(^ (find "catalog-codex-" (trip id.receipt)))))
      (expect-eq !>(+(receipt-count.operating.before)) !>(receipt-count.operating.after))
      (expect-eq !>(cancel) !>((cancel-on moves wire)))
      (expect-eq !>(~) !>(catalog-active.after))
      (expect-eq !>(models.before) !>(models.after))
      (expect-eq !>(after) !>((saved core)))
    ==
  =/  large=sign-arvo  [%iris %http-response %finished [200 ~] `['text/plain' 1.048.577 'x']]
  ;:  weld
    (check fixed-now wire (finished 503 ~ 'private error') %catalog-http-error %.n)
    (check fixed-now wire cancelled %catalog-cancelled %.n)
    (check fixed-now wire (progress 1.048.577) %catalog-too-large %.y)
    (check fixed-now wire large %catalog-too-large %.n)
    (check fixed-now wire (finished 200 ~ '{"data":[]}') %invalid-model-catalog %.n)
    (check deadline.active wire (finished 200 ~ (catalog-body 'late' 'Late')) %catalog-timeout %.n)
    (check deadline.active timer wake %catalog-timeout %.y)
  ==
::
++  test-manifest-reply-deadline
  ^-  tang
  =/  pending  (do ag [%fetch-remote-manifest ~nec])
  =/  fact=sign:agent:gall  [%fact %noun !>([%0 `(list manifest-entry)`~[[/notes/txt 'Notes' %txt 10]]])]
  =/  early  (when pending (add fixed-now ~s44))
  =/  taken  +:(on-agent:early /shared-manifest/~nec fact)
  =/  before  (~(got by remote-manifests:(saved taken)) ~nec)
  =^  delayed  taken  (on-arvo:(when taken (add fixed-now ~s45)) /shared-manifest-timeout/~nec wake)
  ;:  weld
    (expect-eq !>(1) !>(rev.before))
    (expect-eq !>(before) !>((~(got by remote-manifests:(saved taken)) ~nec)))
    (expect-eq !>(~) !>((passes delayed)))
  ==
::
::  browsing a ship's shared files takes the first manifest it sends and
::  leaves the subscription; a later fact on that wire, from a ship that
::  never kicked, changes nothing
::
++  test-remote-manifest-is-taken-once
  ^-  tang
  =/  manifest
    |=  label=@t
    ^-  sign:agent:gall
    [%fact %noun !>([%0 `(list manifest-entry)`~[[/notes/txt label %txt 10]]])]
  =/  core  (do ag [%fetch-remote-manifest ~nec])
  =^  first  core  (on-agent:core /shared-manifest/~nec (manifest 'First'))
  =/  taken  (~(got by remote-manifests:(saved core)) ~nec)
  =^  later  core  (on-agent:core /shared-manifest/~nec (manifest 'Later'))
  =/  left
    |=  =card:agent:gall
    ?=([%pass [%shared-manifest *] %agent [@ %seer] %leave ~] card)
  ;:  weld
    (expect-eq !>(1) !>(rev.taken))
    (expect-eq !>(~['First']) !>((turn entries.taken |=(e=manifest-entry label.e))))
    (expect-eq !>(1) !>((lent (skim first left))))
    (expect-eq !>(taken) !>((~(got by remote-manifests:(saved core)) ~nec)))
    (expect-eq !>(~) !>((passes later)))
  ==
::
++  test-remote-manifest-shows-truncation
  ^-  tang
  =/  entries=(list manifest-entry)
    %+  turn  (gulf 1 501)
    |=  n=@ud
    [[%notes (scot %ud n) %txt ~] (scot %ud n) %txt 10]
  =/  core  (do navigation [%fetch-remote-manifest ~nec])
  =/  take
    |=  rows=(list manifest-entry)
    +:(on-agent:core /shared-manifest/~nec [%fact %noun !>([%0 rows])])
  =/  full  (take (scag 500 entries))
  =/  clipped  (take entries)
  =/  taken  (~(got by remote-manifests:(saved clipped)) ~nec)
  =/  page
    |=  agent=agent:gall
    =/  res  -:(send agent owner %'GET' '/apps/seer/stack/~zod/s1?remote=~nec' ~ ~)
    (trip q:(need data.res))
  ;:  weld
    (expect-eq !>(1) !>(rev:(~(got by remote-manifests:(saved full)) ~nec)))
    (expect-eq !>(~) !>((find "showing 500 of" (page full))))
    (expect-eq !>(501) !>(rev.taken))
    (expect-eq !>((scag 500 entries)) !>(entries.taken))
    (expect-eq !>(%.y) !>(?=(^ (find "showing 500 of 501 shared files" (page clipped)))))
  ==
::
++  test-atomic-change-validation
  ^-  tang
  =/  core  ag
  =/  create  stack-plan
  =/  bad-op  card-op.create(title '')
  =/  invalid  (command-for core [%propose-change %bad 'Create' 'Create two entities' ~[stack-op.create bad-op] fences.create])
  =.  core  (do-command core invalid)
  =/  after-invalid  (peek-stack core %planned)
  =.  core  (do core [%propose-change %good 'Create' 'Create two entities' ~[stack-op.create card-op.create] fences.create])
  =/  staged  (peek-stack core %planned)
  =/  request  (~(got by changes:(peek-ai core)) %good)
  =/  query  read-query
  =/  described
    (snag 0 (json-rows (peek-read core query(kind %change, id `%good, projection %detail)) 'changes'))
  =.  core  (do core [%apply-change %good (need plan.request)])
  =/  committed  (need (peek-stack core %planned))
  =/  origin  (~(got by provenance:(peek-ai core)) [%planned %card])
  =/  version  (peek-version core %card ~zod %planned %card)
  =/  edited  (do core [%edit-item ~zod %planned %card 'Edited' *perm-config 'other' 'back'])
  ;:  weld
    (expect-eq !>('invalid') !>((json-text (peek-receipt core invalid) 'status')))
    (expect-eq !>(~) !>(after-invalid))
    (expect-eq !>(~) !>(staged))
    (expect-eq !>(~) !>((json-field described 'provider')))
    (expect-eq !>(~) !>((json-field described 'model_id')))
    (expect-eq !>(~) !>((json-field described 'model_role')))
    (expect-eq !>(%.y) !>((~(has by items.committed) %card)))
    (expect-eq !>(%.y) !>((~(has by review-items.committed) %card)))
    (expect-eq !>(version) !>(revision.origin))
    (expect-eq !>(origin) !>((~(got by provenance:(peek-ai edited)) [%planned %card])))
  ==
::
::  Use the digest in the rendered Inbox form. An intervening edit, even
::  one undone before approval, must also block the first operation.
::
++  test-inbox-plan-approval
  ^-  tang
  =/  core  navigation
  =/  before  (need (peek-stack core %s1))
  =/  create=state-operation
    [%create-card %s1 %c2 'Starboard' 'Which side is starboard?' 'Right when facing forward.' '' '' '']
  =/  edit=state-operation
    :*  %edit-card  %s1  %c1  'Port light'  'What colour is the port light?'  'Red.'
        'Port'  'Which side is port?'  'Left when facing forward.'
    ==
  =/  fences=(list entity-precondition)
    :~  [[%stack ~zod %root %s1] (peek-version core %stack ~zod %root %s1) %.n %.n]
        [[%card ~zod %s1 %c1] (peek-version core %card ~zod %s1 %c1) %.y %.n]
        [[%card ~zod %s1 %c2] ~ %.y %.y]
    ==
  =/  proposal  (command-for core [%propose-change %lights 'Cover both sides' 'Add starboard and revise port' ~[create edit] fences])
  =/  staged  (do-command (agent-via core %*(. bol sap /khan)) proposal)
  =/  inbox  -:(send staged owner %'GET' '/apps/seer/inbox' ~ ~)
  =/  digest  (slav %ux (snag 0 (form-values inbox "digest")))
  =/  approve
    |=  [c=agent:gall hash=@ux]
    =/  epoch  (peek-epoch c)
    =/  body  (crip "change-id=lights&digest={(scow %ux hash)}&idempotency-epoch={(trip epoch)}&operation-id=approve-lights")
    =/  after  +:(send c owner %'POST' '/apps/seer/actions/apply-change' ~ `(as-octs:mimes:html body))
    =/  cmd  (make-command (slav %da epoch) 'approve-lights' [%apply-change %lights hash])
    [library=(need (peek-stack after %s1)) receipt=(peek-receipt after cmd)]
  =/  wrong  (approve staged 0x0)
  =/  revise
    |=  [c=agent:gall text=@t]
    (do c [%edit-item ~zod %s1 %c1 'Port' *perm-config text 'Left when facing forward.'])
  =/  changed  (revise (agent-via staged bol) 'Which side is port on a boat?')
  =/  restored  (revise changed 'Which side is port?')
  =/  stale  (approve restored digest)
  =/  applied  (approve staged digest)
  ;:  weld
    (expect-eq !>('staged') !>((json-text (peek-receipt staged proposal) 'effect')))
    (expect-eq !>(`before) !>((peek-stack staged %s1)))
    (expect-eq !>('plan-digest-mismatch') !>((json-text receipt.wrong 'reason')))
    (expect-eq !>(before) !>(library.wrong))
    (expect-eq !>('stale-precondition') !>((json-text receipt.stale 'reason')))
    (expect-eq !>('none') !>((json-text receipt.stale 'effect')))
    (expect-eq !>((need (peek-stack restored %s1))) !>(library.stale))
    (expect-eq !>('committed') !>((json-text receipt.applied 'effect')))
    (expect-eq !>((scot %ux digest)) !>((json-text receipt.applied 'plan_digest')))
    (expect-eq !>('What colour is the port light?') !>((front-of library.applied %c1)))
    %+  expect-eq  !>(`['Starboard' 'Which side is starboard?' 'Right when facing forward.'])
    !>((bind (~(get by items.library.applied) %c2) item-text:effects))
    (expect-eq !>(items.library.applied) !>(review-items.library.applied))
  ==
::
::  deleting our stack drops the provenance of its cards, as deleting a
::  card drops its own, so a card made again under those names has none;
::  unfollowing another ship's stack of the same name keeps ours
::
++  test-deleted-stack-takes-its-provenance
  ^-  tang
  =/  create  stack-plan
  =/  core
    (do ag [%propose-change %good 'Create' 'Create two entities' ~[stack-op.create card-op.create] fences.create])
  =.  core  (do core [%apply-change %good (need plan:(~(got by changes:(peek-ai core)) %good))])
  =/  applied  provenance:(peek-ai core)
  =/  peer  ~(. seer-agent %*(. bol our ~nec, src ~nec))
  =.  peer  (do peer [%new-stack %planned 'Remote' ~])
  =.  core
    +:(on-agent:core /import/~nec/planned [%fact %seer-stack !>((need (peek-stack peer %planned)))])
  =.  core  (do core [%delete-stack ~nec %planned])
  =/  unfollowed  provenance:(peek-ai core)
  =.  core  (do core [%delete-stack ~zod %planned])
  =.  core  (do core [%new-stack %planned 'Planned' ~])
  =.  core  (do core [%new-item ~zod ~zod %planned %card 'Card' *perm-config 'front' 'back'])
  ;:  weld
    (expect-eq !>(%.y) !>((~(has by applied) [%planned %card])))
    (expect-eq !>(applied) !>(unfollowed))
    (expect-eq !>(%.n) !>((~(has by provenance:(peek-ai core)) [%planned %card])))
  ==
::
++  test-epoch-scry-follows-retirement
  ^-  tang
  =/  read-epoch
    |=  core=agent:gall
    =/  res  (on-peek:core /x/idempotency-epoch)
    ?>  ?=([~ ~ %noun *] res)
    !<(@da q.u.u.res)
  =/  before  (read-epoch ag)
  =/  retire  (make-command before 'retire' [%retire-operation-epoch ~])
  =/  retired  (do-command ag retire)
  =/  after  (read-epoch retired)
  =/  restored  (at-time retired in-one-hour)
  =/  cmd  (make-command after 'create' [%new-stack %fresh 'Fresh' ~])
  =/  applied  (do-command restored cmd)
  ;:  weld
    (expect-eq !>(%.n) !>(=(before after)))
    (expect-eq !>((peek-epoch retired)) !>((scot %da after)))
    (expect-eq !>(after) !>((read-epoch restored)))
    (expect-eq !>('ok') !>((json-text (peek-receipt applied cmd) 'status')))
  ==
::
++  test-http-path-octets
  ^-  tang
  =/  check
    |=  url=@t
    =/  res  -:(get-blob ag owner url)
    =/  body  (need (de:json:html q:(need data.res)))
    (expect-eq !>([400 'invalid-query']) !>([(status res) (json-text body 'code')]))
  ;:  weld
    (check '/apps/seer/operation-result%00?id=deck')
    (check '/apps/seer/act%00ivity')
    (check (cat 3 '/apps/seer/act' (lsh 3^1 'ivity?x=1')))
  ==
::
++  test-query-field-octets
  ^-  tang
  =/  core  ag
  =/  epoch  (peek-epoch core)
  =/  cmd  (make-command (slav %da epoch) 'deck' [%new-stack %once 'Original' ~])
  =.  core  (do-command core cmd)
  =/  prefix  (crip "/apps/seer/operation-result?idempotency-epoch={(trip epoch)}&")
  =/  lookup
    |=  fields=@t
    =/  res  -:(get-blob core owner (cat 3 prefix fields))
    =/  body  (need (de:json:html q:(need data.res)))
    [(status res) (json-text body ?:(=(200 (status res)) 'status' 'code'))]
  =/  activity  -:(get-blob core owner '/apps/seer/activity?operation-id=deck%00')
  ;:  weld
    (expect-eq !>([200 'ok']) !>((lookup 'operation-id=deck')))
    (expect-eq !>([200 'outcome-unknown']) !>((lookup 'operation-id=deck%2500')))
    (expect-eq !>([400 'invalid-query']) !>((lookup 'operation-id=deck%00')))
    (expect-eq !>([400 'invalid-query']) !>((lookup 'operation-id=de%00ck')))
    (expect-eq !>([400 'invalid-query']) !>((lookup 'operation-id%00=deck')))
    (expect-eq !>([400 'invalid-query']) !>((lookup 'operation-id=deck&digest=0x0%00')))
    (expect-eq !>(404) !>((status activity)))
  ==
::
++  test-http-operation-result
  ^-  tang
  =/  core  ag
  =/  epoch  (peek-epoch core)
  =/  cmd  (make-command (slav %da epoch) 'deck+one &' [%new-stack %once 'Original' ~])
  =.  core  (do-command core cmd)
  =/  lookup
    |=  [query=@t field=@t]
    =/  url  (cat 3 '/apps/seer/operation-result?' query)
    =/  res  -:(send core owner %'GET' url ~ ~)
    =/  body  (need (de:json:html q:(need data.res)))
    :+  (status res)
      (fall (get-header:http 'content-type' headers.response-header.res) '')
    (json-text body field)
  =/  prefix  (crip "idempotency-epoch={(trip epoch)}&operation-id=")
  =/  query  (cat 3 prefix 'deck%2Bone+%26')
  =/  matched  (cat 3 query (cat 3 '&digest=' (scot %ux digest.cmd)))
  =/  invalid  [400 'application/json' 'invalid-query']
  ;:  weld
    (expect-eq !>([200 'application/json' 'ok']) !>((lookup matched 'status')))
    (expect-eq !>([200 'application/json' 'conflict']) !>((lookup (cat 3 query '&digest=0x0') 'status')))
    (expect-eq !>([200 'application/json' 'outcome-unknown']) !>((lookup (cat 3 prefix 'absent') 'status')))
    (expect-eq !>(invalid) !>((lookup 'operation-id=once' 'code')))
    (expect-eq !>(invalid) !>((lookup prefix 'code')))
    (expect-eq !>(invalid) !>((lookup (cat 3 query '&digest=bad') 'code')))
    (expect-eq !>(invalid) !>((lookup (cat 3 prefix (crip (reap 129 'a'))) 'code')))
  ==
::
++  test-operation-replay-and-retirement
  ^-  tang
  =/  core  ag
  =/  original  (make-command (slav %da (peek-epoch core)) 'same-operation' [%new-stack %once 'Original' ~])
  =.  core  (do-command core original)
  =/  receipt  (peek-receipt core original)
  =/  replayed  (do-command core original)
  =/  conflict  (make-command epoch.original operation.original [%new-stack %other 'Other' ~])
  =.  core  (do-command replayed conflict)
  =/  conflict-receipt  (peek-receipt core conflict)
  =.  core  (do core [%retire-operation-epoch ~])
  =.  core  (do-command core conflict)
  ;:  weld
    (expect-eq !>(receipt) !>((peek-receipt replayed original)))
    (expect-eq !>('conflict') !>((json-text conflict-receipt 'status')))
    (expect-eq !>(~) !>((peek-stack core %other)))
    (expect-eq !>('replay-expired') !>((json-text (peek-receipt core original) 'status')))
  ==
::
::  the idempotency digests are fixed: a command's payload digest is the
::  hash of its jammed action and its submission the hash of the jammed
::  [epoch operation action]; a conditional answer's digest hashes
::  [%conditional-answer revision action]
::
++  test-command-digests-are-fixed
  ^-  tang
  =/  act=action  [%new-stack %s1 'Stack one' ~]
  =/  answer=action  [%answered-item ~zod %s1 %c1 %good]
  =/  cmd  (make-command fixed-now 'op' act)
  ;:  weld
    (expect-eq !>(seer-schema-version) !>(schema.cmd))
    ::  sha-256 of the jammed action, computed outside Hoon: a change to
    ::  the action's noun or to the hash moves it
    %+  expect-eq
      !>(`@ux`0xb57e.474a.3460.359a.43d6.1b99.f9bd.e671.9483.47e6.56e7.d9be.059b.dfb7.8d14.6746)
    !>(digest.cmd)
    (expect-eq !>(`@ux`(shax (jam [fixed-now 'op' act]))) !>(submission.cmd))
    (expect-eq !>(`@ux`(shax (jam act))) !>((payload-digest ~ act)))
    %+  expect-eq  !>(`@ux`(shax (jam [%conditional-answer 'rev' answer])))
    !>((payload-digest `'rev' answer))
  ==
::
::  a command whose digest is not its payload's is refused as invalid,
::  with no effect, and that refusal is its operation's outcome: the
::  same operation resent with the right digest changes nothing and is
::  told its id belongs to other content
::
++  test-command-digest-must-match-its-payload
  ^-  tang
  =/  core  ag
  =/  good  (command-for core [%new-stack %s1 'Stack one' ~])
  =/  forged  good(digest (shax (jam `action`[%new-stack %s2 'Stack two' ~])))
  =.  core  (do-command core forged)
  =/  refused  (peek-receipt core forged)
  =.  core  (do-command core good)
  ;:  weld
    (expect-eq !>('invalid') !>((json-text refused 'status')))
    (expect-eq !>('invalid-command') !>((json-text refused 'reason')))
    (expect-eq !>('none') !>((json-text refused 'effect')))
    (expect-eq !>(~) !>((peek-stack core %s1)))
    (expect-eq !>(refused) !>((peek-receipt core forged)))
    (expect-eq !>('conflict') !>((json-text (peek-receipt core good) 'status')))
  ==
::
::  a command for any epoch but the current one is not applied and
::  leaves no receipt: its result reads as expired, and the receipt
::  count does not move
::
++  test-command-outside-the-epoch-changes-nothing
  ^-  tang
  =/  core  ag
  =/  current  (slav %da (peek-epoch core))
  =/  early  (make-command (sub current ~s1) 'early' [%new-stack %s1 'Stack one' ~])
  =/  late  (make-command (add current ~s1) 'late' [%new-stack %s2 'Stack two' ~])
  =/  count  receipt-count.operating:(saved core)
  =.  core  (do-command (do-command core early) late)
  ;:  weld
    (expect-eq !>(~) !>((peek-stack core %s1)))
    (expect-eq !>(~) !>((peek-stack core %s2)))
    (expect-eq !>(count) !>(receipt-count.operating:(saved core)))
    (expect-eq !>('replay-expired') !>((json-text (peek-receipt core early) 'status')))
    (expect-eq !>('replay-expired') !>((json-text (peek-receipt core late) 'status')))
  ==
::
++  test-mcp-replay-after-catalog-refresh
  ^-  tang
  =/  core  (connect ag %codex)
  =/  args=(map @t argument:tool:mcp)
    %-  my
    :~  ['schema_version' %number 3]
        ['idempotency_epoch' %string (peek-epoch core)]
        ['operation_id' %string 'draft']
        ['change_id' %string 'first']
        ['target' %string 'library']
        ['model_id' %string 'codex-test']
        ['prompt' %string 'Add a card']
    ==
  =/  check
    |=  [c=agent:gall input=(map @t argument:tool:mcp)]
    =/  query  (scot %uv (jam [fixed-now 'draft' ~]))
    =/  res  (on-peek:c /x/operation-result/[query])
    ?>  ?=([~ ~ *] res)
    (mutation-replay:api %request-change input (need ((soft json) q.q.u.u.res)))
  =/  prepare
    |=  c=agent:gall
    =/  model  (~(get by models:(peek-ai c)) %codex-test)
    (make-command fixed-now 'draft' (mutation-action:api %request-change ~zod args model))
  =/  first  (check core args)
  =/  cmd  (prepare core)
  =/  native  (do-command core cmd)
  =.  core  (do-command core cmd(submission submission.first))
  =/  receipt  (peek-receipt core cmd)
  =/  refresh
    |=  [c=agent:gall slug=@t]
    =^  cards  c  (run c [%refresh-catalog %codex])
    +:(on-arvo:c (need (wire-headed cards %seer-catalog)) (finished 200 ~ (catalog-body slug 'Test')))
  =/  updated  (refresh (when core (add fixed-now ~s1)) 'test')
  =/  rebuilt  (prepare updated)
  =/  removed  (refresh updated 'other')
  =/  changed  (~(put by args) 'prompt' [%string 'Different'])
  =/  conflict  (need replay:(check removed changed))
  =/  retired  (do removed [%retire-operation-epoch ~])
  ;:  weld
    (expect-eq !>(~) !>(replay.first))
    (expect-eq !>('ok') !>((json-text receipt 'status')))
    (expect-eq !>(~) !>(replay:(check native args)))
    (expect-eq !>(%.n) !>(=(digest.cmd digest.rebuilt)))
    (expect-eq !>(`receipt) !>(replay:(check updated args)))
    (expect-eq !>(%.n) !>((~(has by models:(peek-ai removed)) %codex-test)))
    (expect-eq !>(`receipt) !>(replay:(check removed args)))
    (expect-eq !>('operation-digest-conflict') !>((json-text conflict 'reason')))
    (expect-eq !>((peek-receipt removed rebuilt)) !>(conflict))
    (expect-eq !>('replay-expired') !>((json-text (need replay:(check retired args)) 'status')))
  ==
::
++  test-retirement-distinguishes-issued-provider-work
  ^-  tang
  =/  core  core:connected-question
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%request-change %waiting %library profile 'Add a card' %.y])
  =.  core  +:(web-source core %web 'https://example.invalid/note')
  =^  cards  core  (run core [%retire-operation-epoch ~])
  =/  issued  (need (peek-work core %question %root %q1))
  =/  waiting  (need (peek-work core %change %root %waiting))
  =/  source  (need (peek-work core %context %root %web))
  ;:  weld
    (expect-eq !>(2) !>((lent (cancels cards))))
    (expect-eq !>(%unknown) !>(effect.issued))
    (expect-eq !>(`%outcome-unknown) !>(stop-reason.issued))
    (expect-eq !>(%none) !>(effect.waiting))
    (expect-eq !>(%none) !>(effect.source))
  ==
::
++  test-receipt-limit-refuses-new-attempts
  ^-  tang
  =/  st  (saved (connect rwkv-deck %codex))
  =/  core  (load-state st(receipt-count.operating 4.094))
  =/  model  (~(got by models.st) %codex-test)
  =/  ask=action  [%ask-card %q1 ~zod %s1 %c2 %ask model 'Explain' ~ 65.536 32.768]
  =/  cmd  (command-for core ask)
  =/  refused  (run core ask)
  =/  fetch  (web-source core %page 'https://example.com/page')
  =/  login  (run core [%request-login %login-codex %codex])
  =/  room  (load-state st(receipt-count.operating 4.092))
  =/  started  (run room ask)
  ;:  weld
    (expect-eq !>('receipt-limit') !>((json-text (peek-receipt +.refused cmd) 'reason')))
    (expect-eq !>(~) !>(questions:(peek-ai +.refused)))
    (expect-eq !>(~) !>(contexts:(peek-ai +.fetch)))
    (expect-eq !>(~) !>((peek-logins +.login)))
    (expect-eq !>(~) !>((requests -.refused)))
    (expect-eq !>(~) !>((requests -.fetch)))
    (expect-eq !>(~) !>((requests -.login)))
    (expect-eq !>(%.y) !>(?=(^ (request-on -.started (request-wire +.started %question %q1 1)))))
    (expect-eq !>(4.094) !>(receipt-count.operating:(saved +.started)))
  ==
::
++  test-receipt-limit-settles-dispatched-work
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =^  ignored  core  (web-source core %page 'https://example.com/page')
  =^  refresh  core  (run core [%refresh-catalog %codex])
  =/  catalog  (need (wire-headed refresh %seer-catalog))
  =/  st  (saved core)
  =.  core  (load-state st(receipt-count.operating 4.095))
  =.  core  +:(on-arvo:core catalog (finished 200 ~ (catalog-body 'next' 'Next')))
  =/  full  operating:(saved core)
  =.  core  +:(on-arvo:core (request-wire core %context %page 1) (finished 200 ~ 'Saved text'))
  =/  wire  (request-wire core %question %q1 1)
  =/  answered  +:(on-arvo:core wire (finished 200 ~ (codex-answer 'Because.' 10 5)))
  =/  failed  +:(on-arvo:core wire cancelled)
  =/  expired  (on-arvo:(when core (add fixed-now ~m3)) (deadline-wire core %question %q1 1) wake)
  =/  job  (need (peek-work +.expired %question %root %q1))
  =/  late  +:(on-arvo:answered wire cancelled)
  ;:  weld
    (expect-eq !>(%ready) !>(status:(~(got by contexts:(peek-ai core)) %page)))
    (expect-eq !>(%.y) !>((~(has by models:(peek-ai core)) %codex-next)))
    (expect-eq !>(4.096) !>(receipt-count.full))
    (expect-eq !>('Because.') !>(response:(~(got by questions:(peek-ai answered)) %q1)))
    (expect-eq !>(%succeeded) !>(execution:(need (peek-work answered %question %root %q1))))
    (expect-eq !>('unreachable') !>(response:(~(got by questions:(peek-ai failed)) %q1)))
    (expect-eq !>(%failed) !>(execution:(need (peek-work failed %question %root %q1))))
    (expect-eq !>([%failed %unknown `%timeout]) !>([execution.job effect.job stop-reason.job]))
    (expect-eq !>(%.y) !>((cancel-on -.expired wire)))
    (expect-eq !>((saved answered)) !>((saved late)))
    (expect-eq !>(4.096) !>(receipt-count.operating:(saved answered)))
    (expect-eq !>(receipts.full) !>(receipts.operating:(saved answered)))
  ==
::
++  test-receipt-limit-settles-account-requests
  ^-  tang
  =/  core  (do (when ag (sub fixed-now ~s5)) [%request-login %login-codex %codex])
  =.  core
    +:(on-arvo:core (login-wire %login-codex %usercode 1) (finished 200 ~ '{"device_auth_id":"dev-1","user_code":"ABCD-EFGH","interval":5}'))
  =.  core  (when core fixed-now)
  =^  polling  core  (on-arvo:core (poll-wire %login-codex 1) wake)
  =/  poll  (need (wire-headed polling %seer-login))
  =.  core
    +:(on-arvo:core poll (finished 200 ~ '{"authorization_code":"code-1","code_verifier":"ver-1"}'))
  =.  core  (do core [%import-account %claude %oauth 'old-access' 'old-refresh' 'acct' `(add fixed-now ~m3) 'user:inference'])
  =/  st  (saved core)
  =.  core  (load-state st(receipt-count.operating 4.095))
  =^  granted  core  (on-arvo:core (login-wire %login-codex %exchange 1) (finished 200 ~ codex-token-body))
  =/  due  (when core (add fixed-now ~s30))
  =^  cancels-out  core  (on-arvo:due /seer-renew-deadline/claude/1 wake)
  =/  slot  (~(got by (peek-accounts core)) %claude)
  ;:  weld
    (expect-eq !>(%done) !>(status:(~(got by (peek-logins core)) %login-codex)))
    (expect-eq !>(%oauth) !>(method:(~(got by (peek-accounts core)) %codex)))
    (expect-eq !>(~) !>((requests granted)))
    (expect-eq !>(%.n) !>(renewing.slot))
    (expect-eq !>('renewal-timeout') !>(renewal-error.slot))
    (expect-eq !>(~[/seer-renew/claude/1]) !>((cancels cancels-out)))
    (expect-eq !>(4.096) !>(receipt-count.operating:(saved core)))
  ==
::
::  once the epoch holds 4,096 receipts a new operation is refused
::  before it runs and leaves no receipt; retiring the epoch is still
::  accepted, and the next epoch takes operations again
::
++  test-full-receipt-budget-admits-only-retirement
  ^-  tang
  =/  st  (saved ag)
  =.  receipt-count.operating.st  4.096
  =/  core  +:(on-load:~(. seer-agent bol) !>([%3 st]))
  =/  blocked  (command-for core [%new-stack %s1 'Stack one' ~])
  =/  full  (do-command core blocked)
  =/  refused  (peek-receipt full blocked)
  =/  retire  (command-for full [%retire-operation-epoch ~])
  =/  invalid  (do-command full retire(digest 0x0))
  =/  planner  (agent-via full %*(. bol sap /khan))
  =/  denied  (do-command planner retire)
  =/  retired  (do full [%retire-operation-epoch ~])
  =/  again  (command-for retired [%new-stack %s1 'Stack one' ~])
  =/  open  (do-command retired again)
  ;:  weld
    (expect-eq !>(~) !>((peek-stack full %s1)))
    (expect-eq !>(4.096) !>(receipt-count.operating:(saved full)))
    (expect-eq !>(4.096) !>(receipt-count.operating:(saved invalid)))
    (expect-eq !>(4.096) !>(receipt-count.operating:(saved denied)))
    (expect-eq !>('receipt-limit') !>((json-text (peek-receipt invalid retire) 'reason')))
    (expect-eq !>('receipt-limit') !>((json-text (peek-receipt denied retire) 'reason')))
    (expect-eq !>('budget-exhausted') !>((json-text refused 'status')))
    (expect-eq !>('receipt-limit') !>((json-text refused 'reason')))
    (expect-eq !>(%.n) !>(=((peek-epoch full) (peek-epoch retired))))
    (expect-eq !>(1) !>(receipt-count.operating:(saved retired)))
    (expect-eq !>('ok') !>((json-text (peek-receipt open again) 'status')))
    (expect-eq !>(%.y) !>(?=(^ (peek-stack open %s1))))
  ==
::
::  give the importer a tab-separated file through its two clay reads.
::
++  import-lines
  |=  lines=wain
  (import-bulk ag %bulk %txt lines)
::
++  import-bulk
  |=  [initial=agent:gall file=@ta data=$%([%txt wain] [%js @t])]
  ^-  [status=@tas reason=@tas stacks=@ud cards=@ud]
  =/  attempt
    |.
    =/  core  initial
    =/  cmd  (command-for core [%import-file /[file]/[-.data]])
    =^  moves  core  (on-poke:core %seer-action !>(cmd))
    =/  receipt  (~(got by receipts.operating:(saved core)) [epoch.cmd operation.cmd])
    =/  replay  (on-poke:core %seer-action !>(cmd))
    ?>  ?&(=(~ (passes -.replay)) =((saved core) (saved +.replay)))
    ?>  ?&(=(~ (passes moves)) =(%import-file action.receipt))
    ?>  =(+(receipt-count.operating:(saved initial)) receipt-count.operating:(saved core))
    ?.  =(%ok status.receipt)
      ?>  ?&  =(%none effect.receipt)
              =(~ after.receipt)
              =((peek-stack initial %bulk) (peek-stack core %bulk))
          ==
      [status.receipt reason.receipt 0 0]
    =/  imported  (need (peek-stack core %bulk))
    =/  count  ~(wyt by items.imported)
    ?>  ?=([[%give %fact [[%seer-primary ~] ~] %seer-primary-delta *] ~] moves)
    ?>  =([%add-stack ~zod imported] !<(primary-delta q.cage.p.i.moves))
    ?>  ?&  =(%committed effect.receipt)
            =(+(count) (lent after.receipt))
            (lien after.receipt |=(f=entity-precondition =([%stack ~zod %root %bulk] key.f)))
        ==
    [status.receipt reason.receipt 1 count]
  =/  result
    %+  mink  [attempt %9 2 %0 1]
    |=  [ref=* pax=*]
    ^-  (unit (unit))
    ?+  pax  ~
      [%cy *]  ``[`0 ~]
      [%cx *]  ``+.data
    ==
  ?>  ?=(%0 -.result)
  ;;([@tas @tas @ud @ud] product.result)
::
++  test-import-file-last-receipt
  ^-  tang
  =/  st  (saved ag)
  =/  core  (load-state st(receipt-count.operating 4.095))
  =/  lines  (turn (gulf 1 256) |=(i=@ud (crip "Question {<i>}\09Answer")))
  (expect-eq !>([%ok %ok 1 256]) !>((import-bulk core %bulk %txt lines)))
::
++  test-import-file-name-conflict
  ^-  tang
  =/  core  (do ag [%new-stack %bulk 'Existing' ~])
  =/  lines  ~['Question\09Answer']
  ;:  weld
    (expect-eq !>([%ok %ok 1 1]) !>((import-bulk ag 'Bulk' %txt lines)))
    (expect-eq !>([%conflict %stack-id-in-use 0 0]) !>((import-bulk core 'Bulk' %txt lines)))
  ==
::
::  A successful one-shot watch returns one direct noun, then a kick.
::
++  shared-payload
  |=  cards=(list card:agent:gall)
  =/  direct
    %+  skim  cards
    |=(c=card:agent:gall ?=([%give ?(%fact %kick) ~ *] c))
  ?>  ?=([[%give %fact ~ %noun *] [%give %kick ~ ~] ~] direct)
  q.q.cage.p.i.direct
::
++  watch-shared-notes
  |=  peer=agent:gall
  ^-  (unit @t)
  =/  reply  (mole |.(-:(on-watch:peer /shared-context/file/base/notes/txt)))
  ?~  reply  ~
  =/  file  ;;([%1 @t @tas data=acquired-context] (shared-payload u.reply))
  `content.data.file
::
::  The file stays readable in Clay. Unsharing must remove it from the
::  public manifest and deny a ship that already knows the path.
::
++  test-unshare-revokes-public-file
  ^-  tang
  =/  attempt
    |.
    =/  inspect
      |=  core=agent:gall
      ^-  [(list path) (unit @t)]
      =/  peer  ~(. core %*(. bol src ~nec))
      =/  manifest  ;;([%0 (list manifest-entry)] (shared-payload -:(on-watch:peer /shared-context)))
      :-  (turn +.manifest |=(entry=manifest-entry pax.entry))
      (watch-shared-notes peer)
    =/  shared  (do ag [%share-clay-context /base/notes/txt])
    =/  revoked  (do shared [%unshare-clay-context /base/notes/txt])
    [(inspect shared) (inspect revoked)]
  =/  result
    %+  mock  [attempt %9 2 %0 1]
    |=  [ref=* pax=*]
    ^-  (unit (unit))
    ?+  pax  ~
      [%cy *]  ``[`0 ~]
      [%cw *]  ``[1 fixed-now]
      [%cx *]  ``~['Text']
    ==
  ?:  ?=(%2 -.result)  [leaf+"shared watch failed" p.result]
  ?>  ?=(%0 -.result)
  =/  reads  ;;([[(list path) (unit @t)] [(list path) (unit @t)]] p.result)
  ;:  weld
    (expect-eq !>([~[/base/notes/txt] `'Text']) !>(-.reads))
    (expect-eq !>([~ ~]) !>(+.reads))
  ==
::
++  test-shared-path-must-be-a-file
  ^-  tang
  =/  check
    |=  [initial=(unit @t) later=(unit @t) expected=[registered=? sizes=(list @ud) served=(unit @t)]]
    ^-  tang
    =/  attempt
      |.
      =/  core  (do ag [%share-clay-context /base/notes/txt])
      =/  registered  (~(has by shared-context:(saved core)) /base/notes/txt)
      =/  peer  ~(. core %*(. bol src ~nec, now in-one-hour))
      =/  manifest  ;;([%0 (list manifest-entry)] (shared-payload -:(on-watch:peer /shared-context)))
      =/  sizes  (turn +.manifest |=(entry=manifest-entry size.entry))
      [registered sizes (watch-shared-notes peer)]
    =/  result
      %+  mock  [attempt %9 2 %0 1]
      |=  [ref=* pax=*]
      ^-  (unit (unit))
      ?+  pax  ~
        [%cy *]
          =/  first  =(pax /cy/~zod/base/(scot %da fixed-now)/notes/txt)
          ?:  ?=(^ ?:(first initial later))  ``[`0 ~]
          ``[~ ~]
        [%cw *]  ``[1 fixed-now]
        [%ct *]  ``~[/notes/txt/child/txt]
        [%cx *]
          =/  first  =(pax /cx/~zod/base/(scot %da fixed-now)/notes/txt)
          ``(need ?:(first initial later))
      ==
    ?:  ?=(%2 -.result)  [leaf+"shared watch failed" p.result]
    ?>  ?=(%0 -.result)
    (expect-eq !>(expected) !>(p.result))
  =/  limit=@t  (lsh [3 131.071] 'x')
  =/  oversized=@t  (lsh [3 131.072] 'x')
  ;:  weld
    (check `'Text' `'Updated' [%.y ~[7] `'Updated'])
    (check ~ ~ [%.n ~ ~])
    (check `'Text' ~ [%.y ~ ~])
    (check `'' `'Updated' [%.n ~ ~])
    (check `'Text' `'' [%.y ~ ~])
    (check `limit `limit [%.y ~[131.072] `limit])
    (check `oversized `'Updated' [%.n ~ ~])
    (check `'Text' `oversized [%.y ~ ~])
  ==

++  test-import-requires-tab
  ^-  tang
  =/  first  'First\09one'
  =/  last  'Last\09two'
  =/  refused  [%invalid %invalid-import-row 0 0]
  ;:  weld
    (expect-eq !>(refused) !>((import-lines ~[first 'missing tab' last])))
    (expect-eq !>(refused) !>((import-lines ~['missing tab'])))
    (expect-eq !>(refused) !>((import-lines ~[first 'bad\09control\01byte'])))
    (expect-eq !>([%ok %ok 1 2]) !>((import-lines ~['' first '\0d' last ''])))
  ==
::
++  test-import-distinct-answers
  ^-  tang
  =/  imported  (import-lines ~['Question\09First' 'Question\09Second'])
  (expect-eq !>([%ok %ok 1 2]) !>(imported))
::
++  test-import-file-bytes
  ^-  tang
  ::  Use an atom mark for bytes that %txt loses when splitting at LF.
  =/  text  'Café\09un\0d\0aThé\09deux'
  =/  bad  (cat 3 'Question\09' 0xc3)
  =/  nul  (import-bulk ag %bulk %js 'First\09one\00\0aSecond\09two')
  ;:  weld
    (expect-eq !>([%ok %ok 1 2]) !>((import-lines (to-wain:format text))))
    (expect-eq !>([%ok %ok 1 2]) !>((import-bulk ag %bulk %js text)))
    (expect-eq !>([%invalid %invalid-utf8 0 0]) !>((import-bulk ag %bulk %js bad)))
    (expect-eq !>([%invalid %invalid-utf8 0 0]) !>((import-lines ~['First\09one' bad])))
    (expect-eq !>([%invalid 0 0]) !>([status.nul stacks.nul cards.nul]))
  ==
::
++  test-stack-budget-file
  ^-  tang
  =/  import-rows
    |=  count=@ud
    %-  import-lines
    %+  turn  (gulf 1 count)
    |=(i=@ud (crip "Question {<i>}\09Answer"))
  ;:  weld
    (expect-eq !>([%ok %ok 1 1.024]) !>((import-rows 1.024)))
    (expect-eq !>([%budget-exhausted %affected-limit 0 0]) !>((import-rows 1.025)))
  ==
::
::  A followed stack is not admitted by +apply-command. Its copy,
::  unfollow, and local review and deletion are separate commands.
::
++  bulk-follow
  |=  count=@ud
  ^-  agent:gall
  =/  rows=items
    %-  malt
    %+  turn  (gulf 1 count)
    |=  i=@ud
    =/  id=@tas  (cat 3 'c' (decimal-text i))
    =/  row  *item
    [id row(name id, author.content ~nec, filename.content id)]
  =/  source  (create-stack:effects [~nec 'Bulk' %bulk %none fixed-now fixed-now] rows)
  +:(on-agent:ag /import/~nec/bulk [%fact %seer-stack !>(source)])
::
++  test-change-budget-includes-request
  ^-  tang
  =/  core  (do (bulk-follow 255) [%copy-stack ~nec %bulk %.n])
  =/  op=state-operation  [%delete-stack %bulk '' '' '' '' 'Bulk' '' '']
  =/  fences  (capture-preconditions:effects ~zod versions.operating:(saved core) ~[op])
  =/  cmd  (command-for core [%propose-change %drop 'Delete' 'Remove bulk' ~[op] fences])
  =.  core  (do-command core cmd)
  =/  receipt  (peek-receipt core cmd)
  ;:  weld
    (expect-eq !>('budget-exhausted') !>((json-text receipt 'status')))
    (expect-eq !>('affected-limit') !>((json-text receipt 'reason')))
    (expect-eq !>(%.n) !>((~(has by changes:(peek-ai core)) %drop)))
  ==
::
++  test-change-budget-counts-archived-contexts-once
  ^-  tang
  ::  253 cards, their stack, the change and one active source fit.
  ::  queueing an already queued card stamps neither it nor its parent.
  =/  core  (do (bulk-follow 253) [%copy-stack ~nec %bulk %.n])
  =.  core  (do core [%new-stack %s1 'Other' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c1 'Card' *perm-config 'front' 'back'])
  =.  core  (do core [%add-context-source %note [%stack ~zod %bulk `%c1] %note 'Note' '' 'Text'])
  =/  ops=(list state-operation)
    :~  [%delete-stack %bulk '' '' '' '' 'Bulk' '' '']
        [%queue-card %s1 %c1 '' '' '' 'Card' 'front' 'back']
    ==
  =/  fences  (capture-preconditions:effects ~zod versions.operating:(saved core) ops)
  =.  core  (do core [%propose-change %drop 'Delete' 'Remove bulk' ops fences])
  =/  digest  (need plan:(~(got by changes:(peek-ai core)) %drop))
  =.  core  (do core [%add-context-source %extra [%stack ~zod %bulk ~] %note 'Extra' '' 'Text'])
  =/  preview  (need ((soft json) (peek-noun core /x/preview-change/drop/[(scot %ud 262.144)])))
  =/  inbox  -:(send core owner %'GET' '/apps/seer/inbox' ~ ~)
  =/  cmd  (command-for core [%apply-change %drop digest])
  =/  refused  (do-command core cmd)
  =/  ready  (do refused [%remove-context-source %extra])
  =/  applied  (do ready [%apply-change %drop digest])
  ;:  weld
    (expect-eq !>('budget-exhausted') !>((json-text preview 'status')))
    (expect-eq !>('affected-limit') !>((json-text preview 'reason')))
    (expect-eq !>(`(list @t)`~) !>((form-values inbox "digest")))
    (expect-eq !>('affected-limit') !>((json-text (peek-receipt refused cmd) 'reason')))
    (expect-eq !>((peek-stack core %bulk)) !>((peek-stack refused %bulk)))
    (expect-eq !>(~) !>((peek-stack applied %bulk)))
    (expect-eq !>(%.n) !>(active:(~(got by contexts:(peek-ai applied)) %note)))
    (expect-eq !>(%applied) !>(status:(~(got by changes:(peek-ai applied)) %drop)))
  ==
::
++  test-stack-budget-commands
  ^-  tang
  =/  core  (bulk-follow 1.024)
  =/  local  (do core [%copy-stack ~nec %bulk %.n])
  =/  gone  (do core [%delete-stack ~nec %bulk])
  =/  reviewed  (do local [%review-stack ~zod %bulk])
  =/  deleted  (do reviewed [%delete-stack ~zod %bulk])
  =/  copy  (peek-stack local %bulk)
  ;:  weld
    (expect-eq !>(1.024) !>(?~(copy 0 ~(wyt by items.u.copy))))
    (expect-eq !>(1.024) !>((lent (peek-queue reviewed))))
    (expect-eq !>(~) !>((peek-stack deleted %bulk)))
    (expect-eq !>(~) !>((peek-queue deleted)))
    (expect-eq !>(%.n) !>((~(has by stack-subs:(saved gone)) [~nec %bulk])))
  ==
::
++  test-stack-budget-refuses-oversize
  ^-  tang
  =/  core  (bulk-follow 1.025)
  =/  cmd  (command-for core [%copy-stack ~nec %bulk %.n])
  =/  ran  (on-poke:core %seer-action !>(cmd))
  =/  after  +.ran
  =/  receipt  (peek-receipt after cmd)
  =/  leave  (command-for after [%delete-stack ~nec %bulk])
  =/  [moves=(list card:agent:gall) gone=agent:gall]  (on-poke:after %seer-action !>(leave))
  =/  result  (~(got by receipts.operating:(saved gone)) [epoch.leave operation.leave])
  ;:  weld
    (expect-eq !>('budget-exhausted') !>((json-text receipt 'status')))
    (expect-eq !>('affected-limit') !>((json-text receipt 'reason')))
    (expect-eq !>('none') !>((json-text receipt 'effect')))
    (expect-eq !>(~) !>((passes -.ran)))
    (expect-eq !>(%.y) !>(=(stack-subs:(saved core) stack-subs:(saved after))))
    (expect-eq !>(%.y) !>(=(versions.operating:(saved core) versions.operating:(saved after))))
    (expect-eq !>(~) !>((peek-stack after %bulk)))
    (expect-eq !>(%ok) !>(status.result))
    (expect-eq !>(~[[%pass /import/~nec/bulk %agent [~nec %seer] %leave ~]]) !>((passes moves)))
    (expect-eq !>(~) !>(stack-subs:(saved gone)))
    (expect-eq !>(%.n) !>(present:(need (peek-version gone %card ~nec %bulk %c1))))
  ==
::
++  test-reset-epoch
  ^-  tang
  =/  current  ag
  =/  later-bowl  bol
  =/  later  ~(. seer-agent later-bowl(now (add fixed-now ~d1)))
  =/  restored  +:(on-load:later on-save:current)
  =/  fresh  +:on-init:later
  ;:  weld
    (expect-eq !>((peek-epoch current)) !>((peek-epoch restored)))
    (expect-eq !>(%.n) !>(=((peek-epoch current) (peek-epoch fresh))))
  ==
::
::  a snapshot followed by a kick ends the watch. following again
::  replaces the cached snapshot and emits only changes.
::
++  test-followed-snapshot-waits-for-explicit-retry
  ^-  tang
  =/  peer  shared-peer
  =.  peer  (do peer [%new-item ~nec ~nec %shared %c1 'Card' *perm-config 'front' 'back'])
  =/  snapshot
    |=  [core=agent:gall peer=agent:gall]
    ^-  (quip card:agent:gall agent:gall)
    (on-agent:core /import/~nec/shared [%fact %seer-stack !>((need (peek-stack peer %shared)))])
  =/  primary
    |=  cards=(list card:agent:gall)
    %+  skim  cards
    |=(c=card:agent:gall ?=([%give %fact [[%seer-primary ~] ~] *] c))
  =/  core  +:(snapshot ag peer)
  =.  peer  (do peer [%edit-item ~nec %shared %c1 'Card' *perm-config 'new front' 'back'])
  =^  kicked  core  (on-agent:core /import/~nec/shared [%kick ~])
  =/  cached  (followed core)
  =^  retry  core  (run core [%import ~nec %shared])
  =^  replaced  core  (snapshot core peer)
  =/  again  -:(snapshot core peer)
  =/  stopped  -:(on-agent:core /import/~nec/shared [%kick ~])
  ;:  weld
    (expect-eq !>(~) !>((passes kicked)))
    (expect-eq !>(~) !>((passes stopped)))
    (expect-eq !>('front') !>((front-of cached %c1)))
    %+  expect-eq  !>(~[[%pass /import/~nec/shared %agent [~nec %seer] %watch /stack/shared]])
    !>((passes retry))
    (expect-eq !>('new front') !>((front-of (followed core) %c1)))
    (expect-eq !>(1) !>((lent (primary replaced))))
    (expect-eq !>(~) !>((primary again)))
  ==
::
++  test-imported-content-revisions
  ^-  tang
  =/  peer-bowl  bol
  =/  peer  ~(. seer-agent peer-bowl(our ~nec, src ~nec))
  =.  peer  (do peer [%new-stack %s1 'Remote stack' ~])
  =.  peer
    (do peer [%new-item ~nec ~nec %s1 %c1 'A' *perm-config 'front' 'back'])
  =/  source  (need (peek-stack peer %s1))
  =/  core  +:(on-agent:ag /import/~nec/s1 [%fact %seer-stack !>(source)])
  =/  first  (need (peek-version core %card ~nec %s1 %c1))
  =.  peer  (do peer [%edit-item ~nec %s1 %c1 'B' *perm-config 'front' 'back'])
  =.  source  (need (peek-stack peer %s1))
  =.  core  +:(on-agent:core /import/~nec/s1 [%fact %seer-primary-delta !>([%update-stack ~nec source])])
  =/  changed  (need (peek-version core %card ~nec %s1 %c1))
  =.  peer  (do peer [%edit-item ~nec %s1 %c1 'A' *perm-config 'front' 'back'])
  =.  source  (need (peek-stack peer %s1))
  =.  core  +:(on-agent:core /import/~nec/s1 [%fact %seer-primary-delta !>([%update-stack ~nec source])])
  =/  restored  (need (peek-version core %card ~nec %s1 %c1))
  ;:  weld
    (expect-eq !>(%.y) !>((gth content-revision.changed content-revision.first)))
    (expect-eq !>(%.y) !>((gth content-revision.restored content-revision.changed)))
    (expect-eq !>(incarnation.first) !>(incarnation.restored))
  ==
::
::  a ship we follow files only the stack the subscription names: one it
::  sends under another owner or name, ours included, is not stored and
::  leaves our own stack of that name alone
::
++  test-followed-ship-files-only-the-followed-stack
  ^-  tang
  =/  peer  shared-peer
  =/  source  (need (peek-stack peer %shared))
  ?>  ?=(%.y -.info.source)
  =/  filed
    |=  [who=@p name=@tas]
    ^-  stack
    source(name name, info [%.y p.info.source(owner who, filename name)])
  =/  deliver
    |=  [core=agent:gall =stack]
    ^-  agent:gall
    +:(on-agent:core /import/~nec/shared [%fact %seer-stack !>(stack)])
  =/  core  (do ag [%new-stack %mine 'Mine' ~])
  =.  core  (deliver core (filed ~bud %other))
  =.  core  (deliver core (filed ~zod %mine))
  =/  spoofed  stack-subs:(saved core)
  =.  core  (deliver core source)
  =/  update
    |=  data=stack
    =/  delta=primary-delta  [%update-stack ~nec data]
    +:(on-agent:core /import/~nec/shared [%fact %seer-primary-delta !>(delta)])
  =/  other  (update (filed ~bud %shared))
  =/  broken  (update source(info [%.n ~]))
  =/  deleted  (do core [%delete-stack ~nec %shared])
  ;:  weld
    (expect-eq !>(~) !>(spoofed))
    (expect-eq !>(source) !>((followed other)))
    (expect-eq !>(source) !>((followed broken)))
    %+  expect-eq  !>(`(list [@p @tas])`~[[~nec %shared]])
    !>(~(tap in ~(key by stack-subs:(saved core))))
    (expect-eq !>(~) !>(stack-subs:(saved deleted)))
    (expect-eq !>(%.y) !>(?=(^ (peek-stack deleted %mine))))
  ==
::
++  test-content-review-and-incarnation
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core
    (do core [%new-item ~zod ~zod %s1 %c1 'A' *perm-config 'front' 'back'])
  =/  first  (need (peek-version core %card ~zod %s1 %c1))
  =/  first-stack  (need (peek-version core %stack ~zod %root %s1))
  =.  core  (do core [%answered-item ~zod %s1 %c1 %good])
  =/  graded  (need (peek-version core %card ~zod %s1 %c1))
  =/  graded-stack  (need (peek-version core %stack ~zod %root %s1))
  =.  core
    (do core [%edit-item ~zod %s1 %c1 'B' *perm-config 'front' 'back'])
  =/  edited  (need (peek-version core %card ~zod %s1 %c1))
  =.  core  +:(on-load:ag on-save:core)
  =.  core
    (do core [%edit-item ~zod %s1 %c1 'A' *perm-config 'front' 'back'])
  =/  restored  (need (peek-version core %card ~zod %s1 %c1))
  =.  core  (do core [%delete-item %s1 %c1])
  =/  deleted  (need (peek-version core %card ~zod %s1 %c1))
  =.  core
    (do core [%new-item ~zod ~zod %s1 %c1 'A' *perm-config 'front' 'back'])
  =/  recreated  (need (peek-version core %card ~zod %s1 %c1))
  ;:  weld
    (expect-eq !>(content-revision.first) !>(content-revision.graded))
    (expect-eq !>(content-revision.first-stack) !>(content-revision.graded-stack))
    (expect-eq !>(%.y) !>((gth review-revision.graded review-revision.first)))
    (expect-eq !>(%.y) !>((gth content-revision.edited content-revision.graded)))
    (expect-eq !>(%.y) !>((gth content-revision.restored content-revision.edited)))
    (expect-eq !>(incarnation.first) !>(incarnation.restored))
    (expect-eq !>(%.n) !>(present.deleted))
    (expect-eq !>(%.y) !>(present.recreated))
    (expect-eq !>(%.y) !>((gth incarnation.recreated incarnation.first)))
  ==
::
++  test-missing-stack-actions
  ^-  tang
  =/  core  (do ag [%new-stack %shared 'Local' ~])
  =/  wire  /import/~nec/shared
  =.  core  +:(on-agent:core wire [%fact (stack-feed-watch stack-feed-peer ~zod)])
  =/  deletion=primary-delta  [%delete-stack ~nec %shared]
  =.  core  +:(on-agent:core wire [%fact %seer-primary-delta !>(deletion)])
  =/  before  (saved core)
  =/  check
    |=  act=action
    =/  cmd  (command-for core act)
    =/  result  (on-poke:core %seer-action !>(cmd))
    =/  receipt  (peek-receipt +.result cmd)
    =/  after  (saved +.result)
    ;:  weld
      (expect-eq !>('blocked') !>((json-text receipt 'status')))
      (expect-eq !>('missing-stack') !>((json-text receipt 'reason')))
      (expect-eq !>('none') !>((json-text receipt 'effect')))
      (expect-eq !>(~) !>((passes -.result)))
      (expect-eq !>(stacks.before) !>(stacks.after))
      (expect-eq !>(revision.operating.before) !>(revision.operating.after))
    ==
  ;:  weld
    (check [%copy-stack ~nec %shared %.n])
    (check [%delete-stack ~nec %shared])
    (check [%delete-stack ~zod %absent])
  ==
::
++  test-delete-missing-card
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =/  missing  (command-for core [%delete-item %s1 %absent])
  =/  result  (do-command core missing)
  =/  receipt  (peek-receipt result missing)
  ;:  weld
    (expect-eq !>('blocked') !>((json-text receipt 'status')))
    (expect-eq !>('missing-card') !>((json-text receipt 'reason')))
    (expect-eq !>((peek-stack core %s1)) !>((peek-stack result %s1)))
  ==
::
++  test-versioned-command-boundary
  ^-  tang
  =/  act=action  [%new-stack %wire-test 'Wire test' ~]
  =/  old-wire  (mule |.((on-poke:ag %seer-action !>(act))))
  =/  cmd  (command-for ag act)
  =/  foreign  (agent-via ag %*(. bol src ~nec, sap ~))
  =/  wrong-version  cmd(schema +(seer-schema-version))
  =/  rejected  (do-command ag wrong-version)
  =/  receipt  (peek-receipt rejected wrong-version)
  =/  accepted  (do-command ag cmd)
  ;:  weld
    (expect-eq !>(%.y) !>(?=(%| -.old-wire)))
    (expect-fail |.((do-command foreign cmd)))
    (expect-eq !>('invalid-command') !>((json-text receipt 'reason')))
    (expect-eq !>(~) !>((peek-stack rejected %wire-test)))
    (expect-eq !>(%.y) !>(?=(^ (peek-stack accepted %wire-test))))
  ==
::
++  test-import-only-opens-new-foreign-watches
  ^-  tang
  =/  core  ag
  =/  watch=action  [%import ~nec %s1]
  =/  first  (run core watch)
  =/  blocked
    |=  acked=?
    =/  subscriptions  (~(put by *boat:gall) [/import/~nec/s1 ~nec %seer] [acked /stack/s1])
    =/  watching  (agent-via +.first %*(. bol wex subscriptions))
    =/  cmd  (command-for watching watch)
    =/  result  (run watching watch)
    (json-text (peek-receipt +.result cmd) 'status')
  =/  own  (command-for core [%import ~zod %s1])
  =/  refused  (do-command core own)
  ;:  weld
    (expect-eq !>(~[[%pass /import/~nec/s1 %agent [~nec %seer] %watch /stack/s1]]) !>((passes -.first)))
    (expect-eq !>('blocked') !>((blocked %.n)))
    (expect-eq !>('blocked') !>((blocked %.y)))
    (expect-eq !>('invalid') !>((json-text (peek-receipt refused own) 'status')))
  ==
::
++  test-refused-rewatch-offers-reconnection
  ^-  tang
  =/  source  (need (peek-stack stack-feed-peer %shared))
  =/  core  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(source)])
  =^  kicked  core  (on-agent:core /import/~nec/shared [%kick ~])
  =^  retry  core  (run core [%import ~nec %shared])
  =.  core  +:(on-agent:core /import/~nec/shared [%watch-ack `~])
  =/  url  '/apps/seer/subscriptions'
  =/  page  -:(send core owner %'GET' url ~ ~)
  =/  stack-page  -:(send core owner %'GET' '/apps/seer/stack/~nec/shared' ~ ~)
  =/  html  (trip q:(need data.page))
  =/  body  (crip "ship=~nec&stack=shared&idempotency-epoch={(trip (peek-epoch core))}&operation-id=reconnect")
  =/  sent  (exchange core owner %'POST' '/apps/seer/actions/import' ~ `[(met 3 body) body])
  =/  connected
    |=  acked=?
    ^-  ?
    =/  watches  (~(put by *boat:gall) [/import/~nec/shared ~nec %seer] [acked /stack/shared])
    =/  bowl  (eyre-bowl ~zod 'blob')
    =/  request=inbound-request:eyre
      %*(. *inbound-request:eyre authenticated %.y, request [%'GET' url ~ ~])
    =/  live  (exchange-in 0 (agent-via core.sent bowl(wex watches)) request)
    =/  body  (trip q:(need data.res.live))
    ?&  ?=(^ (find ">Remote<" body))
        ?=(~ (find ">Disconnected<" body))
        ?=(~ (find ">Reconnect<" body))
    ==
  ;:  weld
    (expect-eq !>(source) !>((followed core)))
    (expect-eq !>(%.y) !>(?=(^ (find ">Disconnected<" html))))
    (expect-eq !>(%.y) !>(?=(^ (find ">Disconnected<" (trip q:(need data.stack-page))))))
    (expect-eq !>(%.y) !>(?=(^ (find ">Reconnect<" html))))
    (expect-eq !>(~['~nec']) !>((form-values page "ship")))
    (expect-eq !>(~['shared']) !>((form-values page "stack")))
    (expect-eq !>(~) !>((passes kicked)))
    %+  expect-eq  !>(~[[%pass /import/~nec/shared %agent [~nec %seer] %watch /stack/shared]])
    !>((passes retry))
    (expect-eq !>((passes retry)) !>((passes cards.sent)))
    (expect-eq !>(%.y) !>((connected %.n)))
    (expect-eq !>(%.y) !>((connected %.y)))
  ==
::
::  Local transport is not human authority, including cached schema-2 tools.
::
++  test-planner-transport-cannot-grant-operator-actions
  ^-  tang
  =/  core  (deck-with-cards 'Stack' ~[%c1])
  =.  core  (agent-via core %*(. bol sap /khan))
  =/  grade  (command-for core [%answered-item ~zod %s1 %c1 %good])
  =.  core  (do-command core grade)
  =/  edit  (command-for core [%ask-card %edit-grant ~zod %s1 %c1 %edit fixture-model 'Change it' ~ 65.536 32.768])
  =.  core  (do-command core edit)
  =/  source  (command-for core [%add-context-source %source [%stack ~zod %s1 ~] %note 'Note' '' 'Evidence'])
  =.  core  (do-command core source)
  =/  grant  (command-for core [%set-context-egress %source (silt ~[%codex])])
  =.  core  (do-command core grant)
  =/  spend  (command-for core [%request-change %spend %library fixture-model 'Plan changes' %.y])
  =.  core  (do-command core spend)
  =/  start  (command-for core [%start-change %spend])
  =.  core  (do-command core start)
  =/  login  (command-for core [%request-login %login-codex %codex])
  =.  core  (do-command core login)
  =/  import  (command-for core [%import-account %codex %api-key 'sk-planner-key' '' '' ~ ''])
  =.  core  (do-command core import)
  =/  item  (~(got by items:(need (peek-stack core %s1))) %c1)
  ;:  weld
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core grade) 'status')))
    (expect-eq !>('operator-entrypoint-required') !>((json-text (peek-receipt core grade) 'reason')))
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core edit) 'status')))
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core grant) 'status')))
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core spend) 'status')))
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core start) 'status')))
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core login) 'status')))
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core import) 'status')))
    (expect-eq !>('ok') !>((json-text (peek-receipt core source) 'status')))
    (expect-eq !>(0) !>(`@`box.learn.item))
    (expect-eq !>(%.n) !>((~(has by questions:(peek-ai core)) %edit-grant)))
    (expect-eq !>(~) !>((peek-logins core)))
    (expect-eq !>(~) !>((peek-accounts core)))
  ==
::
++  test-sign-arvo-poke-cannot-answer
  ^-  tang
  =/  core  core:connected-question
  =/  reply  (finished 200 ~ (codex-answer 'Because.' 10 5))
  =/  planner  (agent-via core %*(. bol sap /khan))
  =/  denied  (mule |.((on-poke:planner %sign-arvo !>(reply))))
  =/  operator  (mule |.((on-poke:core %sign-arvo !>(reply))))
  =/  settled  +:(on-arvo:core (request-wire core %question %q1 1) reply)
  ;:  weld
    (expect-eq !>(%.y) !>(?=(%| -.denied)))
    (expect-eq !>(%.y) !>(?=(%| -.operator)))
    (expect-eq !>('Because.') !>(response:(~(got by questions:(peek-ai settled)) %q1)))
  ==
::
::  System transitions come only from the ship's own responses; neither a
::  planner nor the operator can publish one through the poke boundary.
::
++  test-system-actions-are-never-accepted-from-pokes
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =/  untrusted  (agent-via core %*(. bol sap /khan))
  =/  planner  (command-for untrusted [%answer-card-question %q1 1 'Forged' ~ ~])
  =.  untrusted  (do-command untrusted planner)
  =/  operator  (command-for core [%answer-card-question %q1 1 'Forged' ~ ~])
  =.  core  (do-command core operator)
  =/  dispatch  (command-for core [%dispatch-work [%question ~zod %root %q1]])
  =.  core  (do-command core dispatch)
  =/  challenge  (command-for core [%post-login-challenge %login-codex 1 'https://auth.openai.com/codex/device' 'ABCD' 'dev' 5])
  =.  core  (do-command core challenge)
  =/  question  (~(got by questions:(peek-ai core)) %q1)
  ;:  weld
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt untrusted planner) 'status')))
    (expect-eq !>('system-action-required') !>((json-text (peek-receipt untrusted planner) 'reason')))
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core operator) 'status')))
    (expect-eq !>('system-action-required') !>((json-text (peek-receipt core operator) 'reason')))
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core dispatch) 'status')))
    (expect-eq !>('system-action-required') !>((json-text (peek-receipt core dispatch) 'reason')))
    (expect-eq !>('unauthorized') !>((json-text (peek-receipt core challenge) 'status')))
    (expect-eq !>(%working) !>(status.question))
    (expect-eq !>(1) !>(attempt.question))
    (expect-eq !>('') !>(response.question))
  ==
::
++  test-typed-import-checks-provider
  ^-  tang
  =/  replace
    |=  [provider=ai-provider method=account-method access=@t]
    =/  core  (do ag [%import-account provider %api-key 'opaque' '' 'original' ~ ''])
    =/  cmd  (command-for core [%import-account provider method access '' 'replacement' ~ ''])
    =^  cards  core  (on-poke:core %seer-action !>(cmd))
    =/  account  (~(got by (peek-accounts core)) provider)
    :*  (json-text (peek-receipt core cmd) 'reason')
        account.account
        (lent (requests cards))
        (lent (cancels cards))
    ==
  =/  rejected  ['invalid-account' 'original' 0 0]
  ;:  weld
    (expect-eq !>(rejected) !>((replace %codex %api-key 'sk-ant-api03-test-key')))
    (expect-eq !>(rejected) !>((replace %claude %api-key 'sk-test-codex-key')))
    (expect-eq !>(rejected) !>((replace %claude %oauth account-jwt:tokens)))
    (expect-eq !>(['ok' 'replacement' 1 1]) !>((replace %codex %oauth account-jwt:tokens)))
  ==
::
::  Dispatching a draft whose saved status outran its index leaves a
::  working job with a current index. The live core still scans, while
::  reloading its identical save lets the next event use the index.
::
++  provider-scan-fixture
  |=  n=@ud
  ^-  (quip card:agent:gall agent:gall)
  =/  core  (connect (deck-with-cards 'Stack' ~[%c1]) %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =/  st  (saved (do core [%request-change %plan %library profile 'Rename' %.n]))
  =.  st
    |-
    ?:  =(0 n)  st(changed.operating ~)
    =/  id  (@tas (cat 3 'old' (scot %ud n)))
    =/  q  %*(. *card-question id id, owner ~zod, stack %s1, card %c1, status %answered)
    =.  questions.st  (~(put by questions.st) id q)
    =/  view  *agent-view
    =.  questions.data.view  questions.st
    =/  tracker  (agent-tracker ~zod fixed-now *agent-view view operating.st)
    $(n (dec n), operating.st (one:tracker [%question ~zod %root id]))
  =/  draft  (~(got by changes.st) %plan)
  =.  changes.st  (~(put by changes.st) %plan draft(status %pending))
  =/  [cards=(list card:agent:gall) core=agent:gall]  (on-load:ag !>([%4 st]))
  =/  [older=(list card:agent:gall) migrated=agent:gall]  (on-load:ag !>((save-v2 st ~)))
  ?>  ?&(=(cards older) =(q:on-save:core q:on-save:migrated))
  ?>  ?=(^ (request-on cards (request-wire core %change %plan 1)))
  [cards core]
::
++  compare-provider-step
  |=  [core=agent:gall event=(each command wire)]
  ^-  (quip card:agent:gall agent:gall)
  =/  [extra=(list card:agent:gall) loaded=agent:gall]  (on-load:ag on-save:core)
  ?>  ?&(=(-:on-init:ag extra) =(q:on-save:core q:on-save:loaded))
  =/  step
    |=  a=agent:gall
    ?:  ?=(%& -.event)  (on-poke:a %seer-action !>(p.event))
    (on-arvo:a p.event cancelled)
  =/  [cards=(list card:agent:gall) live=agent:gall]  (step core)
  =/  [other=(list card:agent:gall) fresh=agent:gall]  (step loaded)
  ?>  ?&(=(cards other) =(q:on-save:live q:on-save:fresh))
  [cards live]
::
++  test-provider-flush-transitions
  ^-  tang
  =/  core  +:(provider-scan-fixture 0)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =/  ask  (command-for core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =^  held  core  (compare-provider-step core [%& ask])
  =/  draft  (command-for core [%request-change %next %library profile 'Next' %.n])
  =.  core  +:(compare-provider-step core [%& draft])
  =.  core  +:(compare-provider-step core [%& (command-for core [%start-change %next])])
  =/  pending  (saved core)
  =^  first  core  (compare-provider-step core [%| (request-wire core %change %plan 1)])
  =/  one  (request-wire core %question %q1 1)
  =^  second  core  (compare-provider-step core [%| one])
  =/  two  (request-wire core %change %next 1)
  =.  core  +:(compare-provider-step core [%| two])
  =^  retry  core  (compare-provider-step core [%& (command-for core [%retry-card-question %q1])])
  =/  again  (request-wire core %question %q1 2)
  =.  core  +:(compare-provider-step core [%| again])
  =.  core  +:(compare-provider-step core [%& (command-for core [%clear-account %codex])])
  =^  blocked  core  (compare-provider-step core [%& (command-for core [%retry-change %plan])])
  =/  waiting  (need (peek-work core %change %root %plan))
  =^  replay  core  (compare-provider-step core [%& ask])
  =^  resumed  core
    (compare-provider-step core [%& (command-for core [%import-account %codex %api-key 'new' '' '' ~ ''])])
  ;:  weld
    (expect-eq !>(~) !>(held))
    (expect-eq !>(%pending) !>(status:(~(got by questions.pending) %q1)))
    (expect-eq !>(%pending) !>(status:(~(got by changes.pending) %next)))
    (expect-eq !>(`one) !>((wire-headed first %seer-request)))
    (expect-eq !>(`two) !>((wire-headed second %seer-request)))
    (expect-eq !>(`again) !>((wire-headed retry %seer-request)))
    (expect-eq !>([%queued `%sign-in-required]) !>([execution stop-reason]:waiting))
    (expect-eq !>([~ ~]) !>([blocked replay]))
    (expect-eq !>(`(request-wire core %change %plan 2)) !>((wire-headed resumed %seer-request)))
  ==
::
::  One indexed request can hide a missing question until a later event.
::
++  test-provider-flush-partial-index
  ^-  tang
  =/  core  core:connected-question
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%request-change %plan %library profile 'Rename' %.y])
  =.  core  (when core (add fixed-now ~s1))
  =.  core  (do core [%ask-card %q2 ~zod %s1 %c1 %ask profile 'More' ~ 65.536 32.768])
  =/  st  (saved core)
  =.  operating.st  (agent-reindex [%question ~zod %root %q2] ~ fixed-now operating.st)
  =^  idle  core  (on-load:core !>([%4 st]))
  ?>  ?&(=(-:on-init:ag idle) =([%4 st] q:on-save:core))
  =^  first  core  (on-arvo:core (request-wire core %question %q1 1) cancelled)
  =/  plan  (request-wire core %change %plan 1)
  =^  second  core  (on-arvo:core plan cancelled)
  ;:  weld
    (expect-eq !>(`plan) !>((wire-headed first %seer-request)))
    (expect-eq !>(`(request-wire core %question %q2 1)) !>((wire-headed second %seer-request)))
    (expect-eq !>(%working) !>(status:(~(got by questions:(peek-ai core)) %q2)))
  ==
::
++  test-provider-flush-settled-history
  ^-  tang
  =/  core  +:(provider-scan-fixture 1.000)
  =.  core  +:(compare-provider-step core [%| (request-wire core %change %plan 1)])
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =/  ask  (make-command fixed-now 'ask' [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =^  cards  core  (compare-provider-step core [%& ask])
  =/  wire  (request-wire core %question %q1 1)
  =/  working  q:on-save:core
  =^  replay  core  (compare-provider-step core [%& ask])
  ?>  =(working q:on-save:core)
  =.  core  +:(compare-provider-step core [%| wire])
  =/  settled  q:on-save:core
  =^  quiet  core  (compare-provider-step core [%& ask])
  ;:  weld
    (expect-eq !>(`wire) !>((wire-headed cards %seer-request)))
    (expect-eq !>([~ ~]) !>([replay quiet]))
    (expect-eq !>(%.y) !>(=(settled q:on-save:core)))
  ==
::
::  A signed-in provider starts queued work as the ship's own request.
::
++  test-imported-account-dispatches-pending-question
  ^-  tang
  =/  started  connected-question
  =/  question  (~(got by questions:(peek-ai core.started)) %q1)
  =/  job  (need (peek-work core.started %question %root %q1))
  =/  request  (need (request-on cards.started (request-wire core.started %question %q1 1)))
  =/  body  (body-json request)
  ;:  weld
    (expect-eq !>(%working) !>(status.question))
    (expect-eq !>(1) !>(attempt.question))
    (expect-eq !>(%.y) !>(?=(^ packet.question)))
    (expect-eq !>(%running) !>(execution.job))
    (expect-eq !>(1) !>(attempt.job))
    (expect-eq !>(`%codex) !>(provider.job))
    (expect-eq !>(%codex-test) !>(model-id.job))
    (expect-eq !>(%provider-started) !>(checkpoint.job))
    (expect-eq !>([1 0]) !>([invocations consumed-output-bytes]:job))
    (expect-eq !>(%'POST') !>(method.request))
    (expect-eq !>(codex-api-url:net) !>(url.request))
    (expect-eq !>(`'Bearer sk-test-codex-key') !>((header:net header-list.request 'authorization')))
    (expect-eq !>(`'test') !>((get-string:net body 'model')))
    (expect-eq !>(`%.y) !>((get-bool:net body 'stream')))
    (expect-eq !>(~) !>((get:net body 'tools')))
    (expect-eq !>(`(add fixed-now ~m3)) !>((wait-on cards.started (deadline-wire core.started %question %q1 1))))
    (expect-eq !>(1) !>((lent (requests cards.started))))
  ==
::
++  test-signed-out-assistant-admission
  ^-  tang
  =/  ready  (connect navigation %codex)
  =/  profile  (~(got by models:(peek-ai ready)) %codex-test)
  =/  out  (do ready [%clear-account %codex])
  =/  ask=action  [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768]
  =^  held  out  (run out ask)
  =/  waiting  (need (peek-work out %question %root %q1))
  =/  page  (peek-read out %*(. read-query kind %question, id `%q1))
  =/  work  (json-field (snag 0 (json-rows page 'questions')) 'work')
  =/  markup  (en-xml:html (question-stack-page out))
  =/  resumed  out
  =^  cards  resumed  (run out [%import-account %codex %api-key 'key' '' '' ~ ''])
  =/  active  (need (peek-work resumed %question %root %q1))
  =/  option  "value=\"codex-test\""
  ;:  weld
    (expect-eq !>(~) !>((requests held)))
    (expect-eq !>([%queued 0 `%sign-in-required]) !>([execution attempt stop-reason]:waiting))
    (expect-eq !>('sign-in-required') !>((json-text work 'stop_reason')))
    (expect-eq !>(%.y) !>(?=(^ (find "Sign in to resume this request." markup))))
    (expect-eq !>(~) !>((find "Waiting for the assistant" markup)))
    (expect-eq !>(%.y) !>((~(has by models:(peek-ai out)) %codex-test)))
    (expect-eq !>(~) !>((find option markup)))
    (expect-eq !>(%.y) !>(?=(^ (find option (en-xml:html (question-stack-page resumed))))))
    (expect-eq !>([%running 1 ~]) !>([execution attempt stop-reason]:active))
    (expect-eq !>(%.y) !>(?=(^ (wire-headed cards %seer-request))))
  ==
::
++  test-renewable-assistant-admission
  ^-  tang
  =/  st  (saved (connect navigation %codex))
  =/  slot  (oauth-account:tokens 'refresh' `(sub fixed-now ~m1) idle-renewal:tokens)
  =/  core  (load-state st(accounts (~(put by accounts.st) %codex slot)))
  =/  expired  (load-state st(accounts (~(put by accounts.st) %codex slot(refresh ''))))
  =/  option  "value=\"codex-test\""
  =/  picker  (en-xml:html (question-stack-page core))
  =/  fields  'return=stack&owner=~zod&stack=s1&item=c1&question=Explain&model=codex-test&max-bytes=65536&excerpt-bytes=32768&mode=ask'
  =/  sent  (post-form core 'ask-card' (cat 3 fields (version-query core %card ~zod %s1 %c1)))
  =/  markup  (trip q:(need data.res.sent))
  =/  key  (need work.receipt.sent)
  =.  core  core.sent
  =/  check-waiting
    |=  waiting=agent:gall
    ^-  tang
    =/  job  (need (peek-work waiting %question %root id.key))
    =/  page  (en-xml:html (question-stack-page waiting))
    ;:  weld
      (expect-eq !>([%queued 0 ~]) !>([execution attempt stop-reason]:job))
      (expect-eq !>(%.y) !>(?=(^ (find option page))))
      (expect-eq !>(%.y) !>(?=(^ (find "Waiting for the assistant" page))))
      (expect-eq !>(~) !>((find "Sign in to resume" page)))
    ==
  =/  cooling  +:(on-arvo:core /seer-renew/codex/1 (finished 503 ~ ''))
  =/  terminal  +:(on-arvo:core /seer-renew/codex/1 (finished 401 ~ ''))
  =/  paused  (need (peek-work terminal %question %root id.key))
  =/  resumed  (on-arvo:core /seer-renew/codex/1 (finished 200 ~ codex-token-body))
  ;:  weld
    (expect-eq !>(%.y) !>(?=(^ (find option picker))))
    (expect-eq !>(~) !>((find option (en-xml:html (question-stack-page expired)))))
    (expect-eq !>(%.y) !>(?=(^ (find "Request queued." markup))))
    (expect-eq !>(~) !>((find "Sign in to resume" markup)))
    (expect-eq !>(%.y) !>(?=(^ (request-on cards.sent /seer-renew/codex/1))))
    (expect-eq !>(~) !>((wire-headed cards.sent %seer-request)))
    (check-waiting core)
    (check-waiting cooling)
    (expect-eq !>(`%sign-in-required) !>(stop-reason.paused))
    (expect-eq !>(~) !>((find option (en-xml:html (question-stack-page terminal)))))
    (expect-eq !>(%.y) !>(?=(^ (wire-headed -.resumed %seer-request))))
  ==
::
++  test-web-assistant-admission
  ^-  tang
  =/  ready  (connect navigation %codex)
  =/  profile  (~(got by models:(peek-ai ready)) %codex-test)
  =/  busy  (do ready [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  reply  (finished 200 ~ (codex-answer 'Saved' 1 1))
  =/  answered  +:(on-arvo:busy (request-wire busy %question %q1 1) reply)
  =/  out  (do ready [%clear-account %codex])
  =/  check
    |=  [core=agent:gall change=? notice=tape count=@ud]
    ^-  tang
    =/  submitted
      ?:  change
        =.  core  (do core [%request-change %plan %library profile 'Rename' %.n])
        (post-form core 'start-change' 'change-id=plan')
      =/  fields  'return=review&owner=~zod&stack=s1&item=c1&question=Explain&model=codex-test&max-bytes=65536&excerpt-bytes=32768&mode=ask'
      (post-form core 'ask-card' (cat 3 fields (version-query core %card ~zod %s1 %c1)))
    =/  html  (trip q:(need data.res.submitted))
    ;:  weld
      (expect-eq !>(%.y) !>(?=(^ (find notice html))))
      (expect-eq !>(count) !>((lent (requests cards.submitted))))
      ?.  ?&(change =(out core))  ~
      (expect-eq !>(%.y) !>(?=(^ (find "Sign in to resume this request." html))))
    ==
  ;:  weld
    (check ready %.n "Request dispatched." 1)
    (check busy %.n "Request queued." 0)
    (check out %.n "Request queued. Sign in to resume it." 0)
    (check answered %.n "Reused a saved answer." 0)
    (check ready %.y "Request dispatched." 1)
    (check busy %.y "Request queued." 0)
    (check out %.y "Request queued. Sign in to resume it." 0)
  ==
::
++  test-account-change-settles-only-queued-work
  ^-  tang
  =/  core  core:connected-question
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%ask-card %q2 ~zod %s1 %c1 %ask profile 'Explain more' ~ 65.536 32.768])
  =.  core  (do core [%request-change %plan %library profile 'Rename' %.y])
  =/  waiting  (peek-ai core)
  =/  check
    |=  clear=?
    ^-  tang
    =^  removed  core  ?:(clear (run core [%clear-account %codex]) [~ core])
    =/  paused  (need (peek-work core %question %root %q2))
    =^  imported  core  (run core [%import-account %codex %api-key 'replacement' '' 'b' ~ ''])
    =/  running  (~(got by questions:(peek-ai core)) %q1)
    =^  released  core  (on-arvo:core (request-wire core %question %q1 1) (finished 200 ~ (codex-answer 'Answer' 1 1)))
    =/  after  (peek-ai core)
    =/  question  (~(got by questions.after) %q2)
    =/  change  (~(got by changes.after) %plan)
    =/  retried  (run core [%retry-change %plan])
    ?:  clear
      ;:  weld
        (expect-eq !>([%queued `%sign-in-required]) !>([execution stop-reason]:paused))
        (expect-eq !>(~) !>((cancels (weld removed imported))))
        (expect-eq !>(1) !>((lent (requests released))))
        (expect-eq !>(%.y) !>(?|(=(%working status.question) =(%working status.change))))
      ==
    ;:  weld
      (expect-eq !>(~) !>((cancels (weld removed imported))))
      (expect-eq !>(%working) !>(status.running))
      (expect-eq !>(%answered) !>(status:(~(got by questions.after) %q1)))
      (expect-eq !>(~) !>((wire-headed (weld imported released) %seer-request)))
      (expect-eq !>([%failed 'account-changed' 0]) !>([status response attempt]:question))
      (expect-eq !>([%failed 'account-changed' 0]) !>([status response attempt]:change))
      (expect-eq !>(%failed) !>(execution:(need (peek-work core %question %root %q2))))
      (expect-eq !>(%failed) !>(execution:(need (peek-work core %change %root %plan))))
      (expect-eq !>(%.y) !>(?=(^ (request-on -.retried (request-wire +.retried %change %plan 1)))))
    ==
  ;:  weld
    (expect-eq !>(%pending) !>(status:(~(got by questions.waiting) %q2)))
    (expect-eq !>(%pending) !>(status:(~(got by changes.waiting) %plan)))
    (check %.n)
    (check %.y)
  ==
::
++  test-first-import-and-renewal-release-queued-work
  ^-  tang
  =/  core  (connect (do ag [%new-stack %s1 'Stack' ~]) %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%clear-account %codex])
  =/  plan=action  [%request-change %plan %library profile 'Rename' %.y]
  =/  signed-out  (do core plan)
  =/  first  (run signed-out [%import-account %codex %api-key 'new' '' '' ~ ''])
  =.  core  (do core [%import-account %codex %oauth 'old' 'refresh' 'acct-1' `(add fixed-now ~m3) ''])
  =.  core  (do core plan)
  =/  rotated  (on-arvo:core /seer-renew/codex/1 (finished 200 ~ codex-token-body))
  =/  wire  (request-wire core %change %plan 1)
  ;:  weld
    (expect-eq !>(%pending) !>(status:(~(got by changes:(peek-ai signed-out)) %plan)))
    (expect-eq !>(%.y) !>(?=(^ (request-on -.first wire))))
    (expect-eq !>(%pending) !>(status:(~(got by changes:(peek-ai core)) %plan)))
    (expect-eq !>(%.y) !>(?=(^ (request-on -.rotated wire))))
    (expect-eq !>(%working) !>(status:(~(got by changes:(peek-ai +.rotated)) %plan)))
  ==
::
++  test-catalog-belongs-to-sign-in
  ^-  tang
  =/  core  ag
  =^  first  core  (run core [%import-account %codex %api-key 'a' '' '' ~ ''])
  =/  old  (need (wire-headed first %seer-catalog))
  =^  replaced  core  (run core [%import-account %codex %api-key 'b' '' '' ~ ''])
  =/  current  (wire-headed replaced %seer-catalog)
  =.  core  +:(on-arvo:core old (finished 200 ~ (catalog-body 'old' 'Old')))
  =/  stale  models:(peek-ai core)
  =^  removed  core  (run core [%clear-account %codex])
  ;:  weld
    (expect-eq !>(~[old]) !>((cancels replaced)))
    (expect-eq !>(%.y) !>(?&(?=(^ current) !=(old u.current))))
    (expect-eq !>(%.n) !>((~(has by stale) %codex-old)))
    ?~  current  ~
    (expect-eq !>(~[u.current]) !>((cancels removed)))
  ==
::
::  Work that needs an expiring OAuth account waits for one refresh. The
::  rotation and the release of that work happen in one event, the new
::  bearer is what leaves the ship, and a stale rotation answer for a
::  replaced slot changes nothing.
::
++  test-renewal-rotates-and-releases-waiting-work
  ^-  tang
  =/  core  (deck-with-cards 'Stack' ~[%c1])
  =^  imported  core
    (run core [%import-account %claude %oauth 'old-access' 'old-refresh' 'acct' `(add fixed-now ~m3) 'user:inference'])
  =/  waiting-account  (~(got by (peek-accounts core)) %claude)
  =/  renew  (need (request-on imported /seer-renew/claude/1))
  =/  grant  (body-json renew)
  =/  token-body
    %-  en:json:html
    %-  pairs:enjs:format
    :~  ['access_token' s+'new-access']
        ['refresh_token' s+'new-refresh']
        ['expires_in' (numb:enjs:format 3.600)]
    ==
  =/  expired  (when core (need (wait-on imported /seer-renew-deadline/claude/1)))
  =^  late-renewal  expired  (on-arvo:expired /seer-renew/claude/1 (finished 200 ~ token-body))
  =/  timed-out  (~(got by (peek-accounts expired)) %claude)
  =^  rotated  core  (on-arvo:core /seer-renew/claude/1 (finished 200 ~ token-body))
  =/  account  (~(got by (peek-accounts core)) %claude)
  =/  catalog  (need (request-on rotated /seer-catalog/claude/1))
  =/  delayed  (when core (need (wait-on rotated /seer-catalog-deadline/claude/1)))
  =^  late-catalog  delayed
    (on-arvo:delayed /seer-catalog/claude/1 (finished 200 ~ (catalog-body 'claude-test' 'Claude Test')))
  =^  wake-cards  delayed  (on-arvo:delayed /seer-catalog-deadline/claude/1 wake)
  =.  core  +:(on-arvo:core /seer-catalog/claude/1 (finished 200 ~ (catalog-body 'claude-test' 'Claude Test')))
  =/  profile  (~(got by models:(peek-ai core)) %claude-claude-test)
  =^  asked  core  (run core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  request  (need (request-on asked (request-wire core %question %q1 1)))
  =^  replaced  core
    (run core [%import-account %claude %oauth 'third-access' 'third-refresh' 'acct' `in-one-hour 'user:inference'])
  =^  stale  core  (on-arvo:core /seer-renew/claude/1 (finished 200 ~ token-body))
  =/  after  (~(got by (peek-accounts core)) %claude)
  ;:  weld
    (expect-eq !>(%.y) !>(renewing.waiting-account))
    (expect-eq !>(~) !>((request-on imported /seer-catalog/claude/1)))
    (expect-eq !>(claude-token-url:oa) !>(url.renew))
    (expect-eq !>(`'refresh_token') !>((get-string:net grant 'grant_type')))
    (expect-eq !>(`'old-refresh') !>((get-string:net grant 'refresh_token')))
    (expect-eq !>(`(add fixed-now ~s30)) !>((wait-on imported /seer-renew-deadline/claude/1)))
    (expect-eq !>(expires.waiting-account) !>(expires.timed-out))
    (expect-eq !>('renewal-timeout') !>(renewal-error.timed-out))
    (expect-eq !>(0) !>((lent (requests late-renewal))))
    (expect-eq !>(%.n) !>((~(has by models:(peek-ai delayed)) %claude-claude-test)))
    (expect-eq !>(~) !>((cancels :(weld late-renewal late-catalog wake-cards))))
    (expect-eq !>(%.n) !>(renewing.account))
    (expect-eq !>(`in-one-hour) !>(expires.account))
    (expect-eq !>(`'Bearer new-access') !>((header:net header-list.catalog 'authorization')))
    (expect-eq !>(`'Bearer new-access') !>((header:net header-list.request 'authorization')))
    (expect-eq !>(~) !>((find "old-access" (trip (en:json:html (body-json request))))))
    (expect-eq !>(~) !>((passes stale)))
    (expect-eq !>(`in-one-hour) !>(expires.after))
    (expect-eq !>(%.n) !>(renewing.after))
  ==
::
++  test-renewal-keeps-rotation-through-cooldown
  ^-  tang
  =/  soon  (add fixed-now ~m3)
  =/  start  (do ag [%import-account %claude %oauth 'old' 'first' 'acct' `soon ''])
  =/  check
    |=  [at=@da body=@t expected=@t error=@t]
    ^-  tang
    =/  core  (when start at)
    =^  moves  core  (on-arvo:core /seer-renew/claude/1 (finished 200 ~ body))
    =/  slot  (~(got by accounts:(saved core)) %claude)
    =/  due  (add at renewal-cooldown:oa)
    =.  core  (when core due)
    =^  retried  core  (on-arvo:core /seer-renew-cooldown/claude/1 wake)
    =/  request  (need (request-on retried /seer-renew/claude/2))
    =/  stale  +:(on-arvo:core /seer-renew/claude/1 (finished 200 ~ claude-token-body))
    ;:  weld
      (expect-eq !>(['old' `soon error]) !>([access.slot expires.slot error.renewal.slot]))
      (expect-eq !>(~) !>((requests moves)))
      (expect-eq !>(`due) !>((wait-on moves /seer-renew-cooldown/claude/1)))
      (expect-eq !>(`expected) !>((get-string:net (body-json request) 'refresh_token')))
      (expect-eq !>((saved core)) !>((saved stale)))
    ==
  ;:  weld
    (check (add fixed-now renewal-window:oa) claude-token-body 'sk-ant-ort01-refresh' 'renewal-timeout')
    (check fixed-now '{"access_token":"new","refresh_token":"second","expires_in":300}' 'second' 'renewal-failed')
    (check fixed-now '{"access_token":"new","expires_in":10}' 'first' 'renewal-failed')
    (check fixed-now '{"refresh_token":"invalid"}' 'first' 'renewal-failed')
  ==
::
++  test-renewal-cooldown-wake
  ^-  tang
  =/  soon  (add fixed-now ~m3)
  =/  core  (do ag [%import-account %claude %oauth 'a' 'r' 'acct' `soon ''])
  =/  route  /seer-renew-cooldown/claude/1
  =/  due  (add fixed-now renewal-cooldown:oa)
  =/  terminal  (on-arvo:core /seer-renew/claude/1 (finished 401 ~ ''))
  =/  st  (saved core)
  =/  idle  (load-state st(catalog-pending ~))
  =^  quiet  idle  (on-arvo:idle /seer-renew/claude/1 cancelled)
  =^  demand  idle  (run idle [%refresh-catalog %claude])
  =^  failed  core  (on-arvo:core /seer-renew/claude/1 (finished 503 ~ ''))
  =/  early  (on-arvo:core route wake)
  =/  old  (on-arvo:core /seer-renew-deadline/claude/1 wake)
  =/  ready  (when core due)
  =/  stale  (on-arvo:ready /seer-renew-cooldown/claude/0 wake)
  =^  retried  ready  (on-arvo:ready route wake)
  =/  duplicate  (on-arvo:ready route wake)
  ;:  weld
    (expect-eq !>(~) !>((waits -.terminal)))
    (expect-eq !>(~) !>((waits quiet)))
    (expect-eq !>(`due) !>((wait-on demand route)))
    (expect-eq !>(~[[route due]]) !>((waits failed)))
    (expect-eq !>(~) !>((passes :(weld -.early -.old -.stale -.duplicate))))
    (expect-eq !>(%.y) !>(?=(^ (request-on retried /seer-renew/claude/2))))
    (expect-eq !>(`(add due renewal-window:oa)) !>((wait-on retried /seer-renew-deadline/claude/2)))
  ==
::
++  test-reload-renewal-cooldown
  ^-  tang
  =/  soon  (add fixed-now ~m3)
  =/  core  (do ag [%import-account %claude %oauth 'a' 'r' 'acct' `soon ''])
  =.  core  +:(on-arvo:core /seer-renew/claude/1 cancelled)
  =/  due  (add fixed-now renewal-cooldown:oa)
  =/  early  (on-load:ag on-save:core)
  =/  later  ~(. seer-agent %*(. bol now due))
  =/  expired  (on-load:later on-save:core)
  ;:  weld
    (expect-eq !>(`due) !>((wait-on -.early /seer-renew-cooldown/claude/1)))
    (expect-eq !>(~) !>((requests -.early)))
    (expect-eq !>(%.y) !>(?=(^ (request-on -.expired /seer-renew/claude/2))))
    (expect-eq !>(~) !>((wait-on -.expired /seer-renew-cooldown/claude/1)))
  ==
::
++  test-renewal-wake-after-sign-out
  ^-  tang
  =/  core  ag
  =/  soon  (add fixed-now ~m3)
  =.  core  (do core [%import-account %claude %oauth 'a' 'r' 'first' `soon ''])
  =.  core  (do core [%clear-account %claude])
  =.  core  (at-time core (add fixed-now ~s10))
  =.  core  (do core [%import-account %claude %oauth 'b' 's' 'second' `soon ''])
  =.  core  ~(. core %*(. bol now (add fixed-now ~s30)))
  =^  old  core  (on-arvo:core /seer-renew-deadline/claude/1 wake)
  =/  current  (~(got by (peek-accounts core)) %claude)
  =.  core  ~(. core %*(. bol now (add fixed-now ~s40)))
  =^  due  core  (on-arvo:core /seer-renew-deadline/claude/1 wake)
  ;:  weld
    (expect-eq !>(~) !>((cancels old)))
    (expect-eq !>(%.y) !>(renewing.current))
    (expect-eq !>(~[/seer-renew/claude/1]) !>((cancels due)))
    (expect-eq !>(%.n) !>(renewing:(~(got by (peek-accounts core)) %claude)))
  ==
::
::  A completed stream stores the answer and its reported usage.
::
++  test-codex-answer-is-stored-with-usage
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =^  cards  core  (on-arvo:core (request-wire core %question %q1 1) (finished 200 ~ (codex-answer 'Because.' 10 5)))
  =/  question  (~(got by questions:(peek-ai core)) %q1)
  =/  job  (need (peek-work core %question %root %q1))
  =/  page  (peek-read core %*(. read-query kind %question, id `%q1))
  =/  work  (json-field (snag 0 (json-rows page 'questions')) 'work')
  ;:  weld
    (expect-eq !>(n+'1') !>((json-field work 'invocations')))
    (expect-eq !>(n+'8') !>((json-field work 'consumed_output_bytes')))
    (expect-eq !>(%answered) !>(status.question))
    (expect-eq !>('Because.') !>(response.question))
    (expect-eq !>(1) !>(attempt.question))
    (expect-eq !>(%succeeded) !>(execution.job))
    (expect-eq !>(`15) !>(usage.job))
    (expect-eq !>(%.n) !>(retryable.job))
    (expect-eq !>(~) !>((requests cards)))
    (expect-eq !>(%.n) !>(=(~ artifacts.learning:(peek-ai core))))
  ==
::
++  test-activity-counts-a-provider-reply-once
  ^-  tang
  =/  core  core:connected-question
  =/  route  (request-wire core %question %q1 1)
  =.  core  +:(on-arvo:core route (finished 200 ~ (codex-answer 'Café' 10 5)))
  =.  core  +:(on-arvo:core route (finished 200 ~ (codex-answer 'Late reply' 1 1)))
  =/  page  -:(get-blob core owner '/apps/seer/activity')
  =/  html  (trip q:(need data.page))
  ;:  weld
    (expect-eq !>(%.y) !>(?=(^ (find "Calls: 1 of 1" html))))
    (expect-eq !>(%.y) !>(?=(^ (find "Output: 5 of 65.536 bytes" html))))
    (expect-eq !>(%.y) !>(?=(^ (find "Reported usage: 15" html))))
  ==
::
++  test-codex-astra-selection-and-dispatch
  ^-  tang
  =/  core  rwkv-deck
  =^  cards  core
    (run core [%import-account %codex %oauth account-jwt:tokens 'refresh' 'acct-1' `in-one-hour ''])
  =/  wire  (need (wire-headed cards %seer-catalog))
  =/  catalog  (need (request-on cards wire))
  =/  listing
    '{"models":[{"slug":"gpt-6.2-sol"},{"slug":"gpt-6.2-astra"},{"slug":"gpt-6.3-astra","visibility":"list","supported_in_api":true}]}'
  =.  core  +:(on-arvo:core wire (finished 200 ~ listing))
  =/  selected
    |=  agent=agent:gall
    ^-  @t
    =/  page  -:(show agent)
    =/  after
      |=  [tag=tape html=tape]
      (slag (add (need (find tag html)) (lent tag)) html)
    =/  options  (after "name=\"model\"" (trip q:(need data.page)))
    =/  value  (after "value=\"" options)
    (crip (scag (need (find "\"" value)) value))
  =/  send-model
    |=  id=@t
    =/  fields  (cat 3 'return=review&owner=~zod&stack=s1&item=c2&question=Explain&mode=ask&max-bytes=65536&excerpt-bytes=32768' (version-query core %card ~zod %s1 %c2))
    =/  body  (crip "{(trip fields)}&model={(trip id)}&idempotency-epoch={(trip (peek-epoch core))}&operation-id=ask")
    =/  sent  (exchange core owner %'POST' '/apps/seer/actions/ask-card' ~ `(as-octs:mimes:html body))
    =/  request  req:(snag 0 (requests cards.sent))
    (json-text (body-json request) 'model')
  =/  choice  (selected core)
  =/  again  core
  =^  refresh  again  (run again [%refresh-catalog %codex])
  =/  hidden
    '{"models":[{"slug":"gpt-6.2-sol"},{"slug":"gpt-6.3-astra","visibility":"hide"}]}'
  =.  again  +:(on-arvo:again (need (wire-headed refresh %seer-catalog)) (finished 200 ~ hidden))
  ;:  weld
    (expect-eq !>(codex-catalog-oauth:net) !>(url.catalog))
    (expect-eq !>(`codex-user-agent:net) !>((header:net header-list.catalog 'user-agent')))
    (expect-eq !>('codex-gpt-6-3-astra') !>(choice))
    (expect-eq !>('gpt-6.3-astra') !>((send-model choice)))
    (expect-eq !>('gpt-6.2-sol') !>((send-model 'codex-gpt-6-2-sol')))
    (expect-eq !>('codex-gpt-6-2-sol') !>((selected again)))
  ==
::
++  test-codex-astra-beyond-catalog-limit
  ^-  tang
  =/  core  (connect ag %codex)
  =^  cards  core  (run core [%refresh-catalog %codex])
  =/  listed
    %+  turn  (gulf 1 128)
    |=  n=@ud
    (pairs:enjs:format ~[['id' s+(cat 3 'model-' (scot %ud n))]])
  =/  rows  (snoc listed (pairs:enjs:format ~[['id' s+'gpt-6.3-astra']]))
  =/  body  (en:json:html (pairs:enjs:format ~[['data' a+rows]]))
  =.  core  +:(on-arvo:core (need (wire-headed cards %seer-catalog)) (finished 200 ~ body))
  =/  models  models:(peek-ai core)
  ;:  weld
    (expect-eq !>(128) !>(~(wyt by models)))
    (expect-eq !>(%.y) !>((~(has by models) %codex-gpt-6-3-astra)))
    (expect-eq !>(%.y) !>((~(has by models) %codex-model-127)))
    (expect-eq !>(%.n) !>((~(has by models) %codex-model-128)))
  ==
::
::  Supply the same two local reads as Toil's v7 contract. All transport,
::  packet construction, commands and returned facts run through Gall arms.
+$  poke-result  [(list card:agent:gall) agent:gall]
++  with-toil
  |=  [version=@ud attempt=(trap poke-result)]
  ^-  poke-result
  =/  result
    %+  mink  [attempt %9 2 %0 1]
    |=  [ref=* pax=*]
    ^-  (unit (unit))
    ?+  pax  [~ ~]
      [%cd %'~zod' %$ @ ~]  ``~
      [%gu %'~zod' %toil @ %$ ~]  ``!=(version 0)
      [%gx %'~zod' %toil @ %contract %json ~]
        ``(pairs:enjs:format ~[['contract_version' (numb:enjs:format version)]])
      [%gx %'~zod' %toil @ %providers %json ~]
        ``[%a ~[(pairs:enjs:format ~[['active' b+%.y] ['sign_in_again' b+%.n]])]]
    ==
  ?>  ?=(%0 -.result)
  ::  The formula above calls only the typed trap's $ arm. Preserve the
  ::  resulting agent battery; applying its mold would replace that core.
  !<(poke-result [p:!>(*poke-result) product.result])
::
++  test-toil-generation
  ^-  tang
  =/  core  (deck-with-cards 'Stack' ~[%c1])
  =/  old  (saved core)
  =.  core  +:(on-load:ag !>([%3 old]))
  ?>  =(old (saved core))
  =/  act=action  [%ask-card %q1 ~zod %s1 %c1 %ask toil-model 'Explain' ~ 65.536 32.768]
  =/  sent  (with-toil 7 |.((run core act)))
  =/  passes-out  (passes -.sent)
  ?>  ?=([[%pass * %agent [%0 %toil] %watch [%turns @ ~]] *] passes-out)
  =/  route  +<.i.passes-out
  ?>  ?=([%seer-toil %question %q1 @ ~] route)
  =/  cid  (snag 3 `path`route)
  =/  pending  +.sent
  =/  init  (on-agent:pending route [%fact %toil-turn-event !>([%init 0])])
  =/  prompts  (passes -.init)
  ?>  ?=([[%pass * %agent [%0 %toil] %poke %toil-prompt *] ~] prompts)
  =/  prompt  !<([cid=@t text=@t rid=(unit @t)] q.cage.task.q.i.prompts)
  =/  reply
    |=  [a=agent:gall conversation=@t text=@t]
    =/  turn  [%turn conversation 1 fixed-now %provider 'test' %text text]
    (on-agent:a route [%fact %toil-turn-event !>(turn)])
  =/  text  '{"answer":"Here it is","citations":[]}'
  =/  completed  (reply +.init cid text)
  =/  question  (~(got by questions:(peek-ai +.completed)) %q1)
  =/  invalid  (reply +.init cid 'not JSON')
  =/  late  (on-arvo:(when +.init (add fixed-now ~m3)) (deadline-wire +.init %question %q1 1) wake)
  =/  blocked  (with-toil 6 |.((run core act)))
  =/  before  (need (peek-work pending %question %root %q1))
  =/  renewed  +:(on-agent:+.init route [%fact %toil-turn-event !>([%init 0])])
  =/  after  (need (peek-work +.completed %question %root %q1))
  ;:  weld
    (expect-eq !>(0) !>(invocations.before))
    (expect-eq !>(1) !>(invocations:(need (peek-work renewed %question %root %q1))))
    (expect-eq !>([1 10]) !>([invocations consumed-output-bytes]:after))
    (expect-eq !>(~) !>((requests -.sent)))
    (expect-eq !>([cid `cid]) !>([cid.prompt rid.prompt]))
    (expect-eq !>(%.y) !>(?=(^ (find "Explain" (trip text.prompt)))))
    (expect-eq !>([%answered 'Here it is']) !>([status.question response.question]))
    (expect-eq !>(~[[%pass route %agent [~zod %toil] %leave ~]]) !>((passes -.completed)))
    (expect-eq !>((saved +.init)) !>((saved +:(reply +.init 'other' text))))
    (expect-eq !>((saved +.completed)) !>((saved +:(reply +.completed cid text))))
    (expect-eq !>(%failed) !>(status:(~(got by questions:(peek-ai +.invalid)) %q1)))
    (expect-eq !>(`%timeout) !>(stop-reason:(need (peek-work +.late %question %root %q1))))
    (expect-eq !>((saved +.late)) !>((saved +:(reply +.late cid text))))
    (expect-eq !>(~) !>((passes -.blocked)))
  ==
::
++  test-toil-selection
  ^-  tang
  =/  core  (connect rwkv-deck %codex)
  =/  page
    |=  version=@ud
    =/  shown  (exchange-with-toil version core owner %'GET' '/apps/seer/review' ~ ~)
    (trip q:(need data.res.shown))
  =/  ordinary  (page 0)
  =/  both  (page 7)
  =/  direct  (need (find "value=\"codex-test\"" both))
  =/  local  (need (find "value=\"toil\"" both))
  =/  source  (do core [%add-context-source %secret [%stack ~zod %s1 ~] %note 'Private' '' 'secret'])
  =.  source  (do source [%set-context-egress %secret (silt `(list ai-provider)`~[%codex %claude])])
  =/  act=action  [%ask-card %q1 ~zod %s1 %c2 %ask toil-model 'Explain' ~[[%secret 0 ~ %.y %.n]] 65.536 32.768]
  =/  sent  (with-toil 7 |.((run source act)))
  ;:  weld
    (expect-eq !>(~) !>((find "value=\"toil\"" ordinary)))
    (expect-eq !>(%.y) !>((lth direct local)))
    (expect-eq !>(~) !>((passes -.sent)))
    (expect-eq !>('toil-sources') !>(response:(~(got by questions:(peek-ai +.sent)) %q1)))
  ==
::
++  test-toil-web-choice
  ^-  tang
  =/  core  (connect rwkv-deck %codex)
  =/  submit
    |=  [version=@ud model=@t]
    =/  fields  (cat 3 'return=review&owner=~zod&stack=s1&item=c2&question=Explain&mode=ask&max-bytes=65536&excerpt-bytes=32768' (version-query core %card ~zod %s1 %c2))
    =/  body  (crip "{(trip fields)}&model={(trip model)}&idempotency-epoch={(trip (peek-epoch core))}&operation-id=ask")
    =/  sent  (exchange-with-toil version core owner %'POST' '/apps/seer/actions/ask-card' ~ `(as-octs:mimes:html body))
    (passes cards.sent)
  =/  local  (submit 7 'toil')
  =/  direct  (submit 7 'codex-test')
  =/  absent  (submit 0 'codex-test')
  ;:  weld
    (expect-eq !>(%.y) !>(?=([[%pass * %agent [%0 %toil] %watch *] *] local)))
    (expect-eq !>(~) !>((requests local)))
    (expect-eq !>(1) !>((lent (requests absent))))
    (expect-eq !>((requests absent)) !>((requests direct)))
    (expect-eq !>(~) !>((submit 0 'toil')))
  ==
::
++  test-toil-change
  ^-  tang
  =/  act=action  [%request-change %plan %desk toil-model 'Improve review' %.y]
  =/  sent  (with-toil 7 |.((run ag act)))
  =/  moves  (passes -.sent)
  ?>  ?=([[%pass [%seer-toil %change %plan @ ~] %agent [%0 %toil] %watch *] *] moves)
  =/  route  +<.i.moves
  =/  cid  (snag 3 `path`route)
  =/  core  +.sent
  =/  pending  +:(on-agent:core route [%fact %toil-turn-event !>([%init 0])])
  =/  turn  [%turn cid 1 fixed-now %provider 'test' %text '{"summary":"Review","artifact":"A brief","citations":[]}']
  =/  done  +:(on-agent:pending route [%fact %toil-turn-event !>(turn)])
  =/  plan  (~(got by changes:(peek-ai done)) %plan)
  =/  lost  (on-agent:pending route [%kick ~])
  ;:  weld
    (expect-eq !>([%ready 'A brief']) !>([status.plan artifact.plan]))
    %+  expect-eq  !>([1 13])
    !>([invocations consumed-output-bytes]:(need (peek-work done %change %root %plan)))
    (expect-eq !>(%unknown) !>(effect:(need (peek-work +.lost %change %root %plan))))
    (expect-eq !>(~) !>((requests -.lost)))
  ==
::
++  test-assistant-form-choices
  ^-  tang
  =/  core  (connect rwkv-deck %codex)
  =/  post
    |=  [route=@t fields=@t]
    =/  url  (cat 3 '/apps/seer/actions/' route)
    =/  body  (crip "{(trip fields)}&model=codex-test&idempotency-epoch={(trip (peek-epoch core))}&operation-id=submit")
    =/  sent  (exchange core owner %'POST' url ~ `(as-octs:mimes:html body))
    (peek-ai core.sent)
  =/  modes
    |=  choice=@t
    =/  fields  'return=review&owner=~zod&stack=s1&item=c2&question=Explain&max-bytes=65536&excerpt-bytes=32768&mode='
    =/  ai  (post 'ask-card' (rap 3 fields choice (version-query core %card ~zod %s1 %c2) ~))
    (turn ~(val by questions.ai) |=(q=card-question mode.q))
  =/  targets
    |=  choice=@t
    =/  ai  (post 'request-change' (cat 3 'prompt=Revise&target=' choice))
    (turn ~(val by changes.ai) |=(r=change-request target.r))
  ;:  weld
    (expect-eq !>(~[%ask]) !>((modes 'ask')))
    (expect-eq !>(~[%edit]) !>((modes 'edit')))
    (expect-eq !>(~) !>((modes 'other')))
    (expect-eq !>(~[%library]) !>((targets 'library')))
    (expect-eq !>(~[%desk]) !>((targets 'desk')))
    (expect-eq !>(~) !>((targets 'other')))
  ==
::
++  test-assistant-form-rejects-unavailable-sources
  ^-  tang
  =/  core  (connect navigation %codex)
  =.  core  (do core [%add-context-source %note [%stack ~zod %s1 ~] %note 'Note' '' 'Evidence'])
  =.  core  (do core [%set-context-egress %note (silt ~[%codex])])
  =.  core  (do core [%add-context-source %extra [%stack ~zod %s1 ~] %note 'Extra' '' 'More evidence'])
  =.  core  (do core [%set-context-egress %extra (silt ~[%codex])])
  =.  core  (do core [%begin-capture %cap 'Capture' 'Goal' 'Source' 'Owner'])
  =/  post
    |=  [c=agent:gall route=@t fields=@t]
    =/  url  (cat 3 '/apps/seer/actions/' route)
    =/  body
      %-  crip
      ;:  weld
        (trip fields)
        "&model=codex-test&max-bytes=65536&excerpt-bytes=32768"
        "&idempotency-epoch="  (trip (peek-epoch c))  "&operation-id=submit"
      ==
    (exchange c owner %'POST' url ~ `(as-octs:mimes:html body))
  =/  ask  (cat 3 'return=review&owner=~zod&stack=s1&item=c1&question=Explain&mode=ask&context-note=1' (version-query core %card ~zod %s1 %c1))
  =/  active  (post core 'ask-card' (cat 3 ask '&context-id=1&context-other=0&context-extra=1'))
  =/  removed  (do core [%remove-context-source %note])
  =/  stale  (post removed 'ask-card' ask)
  =/  missing  (post core 'ask-card' (cat 3 ask '&context-gone=1'))
  =/  outside  (post core 'prepare-capture' 'capture=cap&context-note=1')
  =/  unavailable
    |=  res=simple-payload:http
    ?=(^ (find "A selected source is no longer available" (trip q:(need data.res))))
  ;:  weld
    (expect-eq !>(1) !>((lent (requests cards.active))))
    (expect-eq !>(~) !>(questions:(peek-ai core.stale)))
    (expect-eq !>(jobs.operating:(saved removed)) !>(jobs.operating:(saved core.stale)))
    (expect-eq !>(%.y) !>((unavailable res.stale)))
    (expect-eq !>(~) !>(questions:(peek-ai core.missing)))
    (expect-eq !>(%.y) !>((unavailable res.missing)))
    (expect-eq !>(captures:(saved core)) !>(captures:(saved core.outside)))
    (expect-eq !>(%.y) !>((unavailable res.outside)))
  ==
::
++  test-question-exclusions-across-scopes
  ^-  tang
  =/  core  (connect navigation %codex)
  =.  core
    =/  remaining=@ud  64
    |-
    ?:  =(0 remaining)  core
    =/  id=@tas  (cat 3 'note-' (scot %ud remaining))
    =.  core  (do core [%add-context-source id [%stack ~zod %s1 ~] %note 'Note' '' 'Text'])
    $(remaining (dec remaining))
  =.  core  (do core [%add-context-source %direct [%stack ~zod %s1 `%c1] %note 'Card' '' 'Evidence'])
  =.  core  (do core [%set-context-egress %direct (silt ~[%codex])])
  =/  ai  (peek-ai core)
  =/  profile  (~(got by models.ai) %codex-test)
  =/  empty  (run core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  fields  'owner=~zod&stack=s1&item=c1&question=Explain&mode=ask&model=codex-test&max-bytes=65536&excerpt-bytes=32768&context-direct=1'
  =/  sent  (post-form core 'ask-card' (cat 3 fields (version-query core %card ~zod %s1 %c1)))
  =/  question  (snag 0 ~(val by questions:(peek-ai core.sent)))
  =/  packet  (~(got by packets.evidence:(peek-ai core.sent)) (need packet.question))
  =/  all=(list evidence-selection)
    (turn ~(tap in ~(key by contexts.ai)) |=(id=@tas [id 0 ~ %.y %.y]))
  =/  over  (do core [%ask-card %q2 ~zod %s1 %c1 %ask profile 'Explain' all 65.536 32.768])
  ;:  weld
    (expect-eq !>(1) !>((lent (requests -.empty))))
    (expect-eq !>(1) !>((lent (requests cards.sent))))
    (expect-eq !>(64) !>((lent (skim entries.packet |=(e=packet-entry =(`%excluded reason.e))))))
    (expect-eq !>(%.y) !>(?=(^ (find "Test · 1 source" (trip q:(need data.res.sent))))))
    (expect-eq !>(%selection-limit) !>(response:(~(got by questions:(peek-ai over)) %q2)))
  ==
::
::  Deliver the same edit after a grade and after changing the title
::  away and back. Only the latter invalidates the editorial grant.
::
++  test-card-edit-rechecks-content-revision
  ^-  tang
  =/  core  (connect rwkv-deck %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =^  cards  core
    (run core [%ask-card %q1 ~zod %s1 %c2 %edit profile 'Revise' ~ 65.536 32.768])
  =/  wire  (need (wire-headed cards %seer-request))
  =/  text  '{"title":"New","front":"Question","back":"Answer","answer":"Revised","citations":[]}'
  =/  body  (codex-stream text 10 5)
  =/  deliver
    |=  pending=agent:gall
    =/  done  +:(on-arvo:pending wire (finished 200 ~ body))
    =/  question  (~(got by questions:(peek-ai done)) %q1)
    =/  card  (~(got by items:(need (peek-stack done %s1))) %c2)
    =/  job  (need (peek-work done %question %root %q1))
    [status.question response.question (item-text:effects card) last-review.card consumed-output-bytes.job]
  =/  graded  (do core [%answered-item ~zod %s1 %c2 %good])
  =/  edited  (do core [%edit-item ~zod %s1 %c2 'Other' *perm-config 'front' 'back'])
  =/  reverted  (do edited [%edit-item ~zod %s1 %c2 'Card' *perm-config 'front' 'back'])
  ;:  weld
    %+  expect-eq  !>([%answered 'Revised' ['New' 'Question' 'Answer'] `fixed-now 24])
    !>((deliver graded))
    %+  expect-eq  !>([%failed 'content-conflict' ['Card' 'front' 'back'] ~ 0])
    !>((deliver reverted))
  ==
::
::  Every provider failure is a named reason and leaves the work retryable.
::
++  test-provider-failures-are-named
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =/  status-of  |=(c=agent:gall status:(~(got by questions:(peek-ai c)) %q1))
  =/  reason-of  |=(c=agent:gall response:(~(got by questions:(peek-ai c)) %q1))
  =^  ignored  core  (on-arvo:core (request-wire core %question %q1 1) (finished 429 ~ 'slow down'))
  =/  limited  [(status-of core) (reason-of core)]
  =/  limited-job  (need (peek-work core %question %root %q1))
  =^  retry-one  core  (run core [%retry-card-question %q1])
  =/  second  (~(got by questions:(peek-ai core)) %q1)
  ::  Without a valid answer, missing text alone would reject the reply.
  =/  tool-call
    %-  sse:stream
    :~  (pairs:enjs:format ~[['type' s+'response.output_item.done'] ['item' (pairs:enjs:format ~[['type' s+'function_call']])]])
        (message-item:stream ~['{"answer":"yes","citations":[]}'])
        (completed-event:stream 1 1)
    ==
  =^  ignored  core  (on-arvo:core (request-wire core %question %q1 2) (finished 200 ~ tool-call))
  =/  tooled  [(status-of core) (reason-of core)]
  =^  retry-two  core  (run core [%retry-card-question %q1])
  =^  ignored  core  (on-arvo:core (request-wire core %question %q1 3) (finished 200 ~ (codex-stream 'plain prose' 1 1)))
  =/  prose  [(status-of core) (reason-of core)]
  =^  retry-three  core  (run core [%retry-card-question %q1])
  =^  ignored  core  (on-arvo:core (request-wire core %question %q1 4) (finished 503 ~ 'down'))
  =/  down  [(status-of core) (reason-of core)]
  =^  retry-four  core  (run core [%retry-card-question %q1])
  =^  ignored  core  (on-arvo:core (request-wire core %question %q1 5) cancelled)
  =/  gone  [(status-of core) (reason-of core)]
  =^  retry-five  core  (run core [%retry-card-question %q1])
  =^  ignored  core  (on-arvo:core (request-wire core %question %q1 6) (finished 401 ~ 'nope'))
  =/  refused  [(status-of core) (reason-of core)]
  ;:  weld
    (expect-eq !>([%failed 'provider-rate-limited']) !>(limited))
    (expect-eq !>(%.y) !>(retryable.limited-job))
    (expect-eq !>(%working) !>(status.second))
    (expect-eq !>(2) !>(attempt.second))
    (expect-eq !>(%.y) !>(?=(^ (request-on retry-one (request-wire core %question %q1 2)))))
    (expect-eq !>([%failed 'invalid-provider-output']) !>(tooled))
    (expect-eq !>([%failed 'invalid-provider-output']) !>(prose))
    (expect-eq !>([%failed 'provider-unavailable']) !>(down))
    (expect-eq !>([%failed 'unreachable']) !>(gone))
    (expect-eq !>([%failed 'provider-unauthorized']) !>(refused))
    (expect-eq !>(6) !>(attempt:(~(got by questions:(peek-ai core)) %q1)))
  ==
::
::  Only the current attempt of running work can settle it.
::
++  test-stale-attempt-responses-are-ignored
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =/  before  (peek-ai core)
  =^  stale  core  (on-arvo:core (request-wire core %question %q1 2) (finished 200 ~ (codex-answer 'Wrong attempt' 1 1)))
  =/  unchanged  (peek-ai core)
  =^  early-deadline  core  (on-arvo:core (deadline-wire core %question %q1 2) wake)
  =/  still-working  (~(got by questions:(peek-ai core)) %q1)
  =^  answer  core  (on-arvo:core (request-wire core %question %q1 1) (finished 200 ~ (codex-answer 'Because.' 10 5)))
  =/  answered  (peek-ai core)
  =^  late  core  (on-arvo:core (request-wire core %question %q1 1) (finished 200 ~ (codex-answer 'Late answer' 1 1)))
  =/  after-late  (peek-ai core)
  =^  late-deadline  core  (on-arvo:core (deadline-wire core %question %q1 1) wake)
  =/  after-deadline  (~(got by questions:(peek-ai core)) %q1)
  ;:  weld
    (expect-eq !>(~) !>((passes stale)))
    (expect-eq !>(before) !>(unchanged))
    (expect-eq !>(~) !>((passes early-deadline)))
    (expect-eq !>(%working) !>(status.still-working))
    (expect-eq !>('Because.') !>(response:(~(got by questions.answered) %q1)))
    (expect-eq !>(~) !>((passes late)))
    (expect-eq !>(answered) !>(after-late))
    (expect-eq !>(~) !>((passes late-deadline)))
    (expect-eq !>(%answered) !>(status.after-deadline))
  ==
::
++  test-recreated-question-fences-iris
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =/  old  (need (wire-headed cards.started %seer-request))
  =^  removed  core  (run core [%delete-card-question %q1])
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =^  sent  core  (run core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  current  (need (wire-headed sent %seer-request))
  =/  late  (finished 200 ~ (codex-answer 'Old' 1 1))
  =.  core  +:(on-arvo:core old late)
  =.  core  +:(on-arvo:core /seer-request/question/q1/1 late)
  =/  waiting  (~(got by questions:(peek-ai core)) %q1)
  =/  stale  (deadline-wire core.started %question %q1 1)
  =/  due  (when core (add fixed-now ~m3))
  =/  ignored  +:(on-arvo:due stale wake)
  =.  core  +:(on-arvo:core current (finished 200 ~ (codex-answer 'New' 1 1)))
  ;:  weld
    (expect-eq !>(~[old]) !>((cancels removed)))
    (expect-eq !>(%.n) !>(=(old current)))
    (expect-eq !>([%working 1]) !>([status attempt]:waiting))
    (expect-eq !>(waiting) !>((~(got by questions:(peek-ai ignored)) %q1)))
    (expect-eq !>('New') !>(response:(~(got by questions:(peek-ai core)) %q1)))
  ==
::
++  test-reload-fences-uncorrelated-request
  ^-  tang
  =/  core  ag
  =/  st  (saved core:connected-question)
  =/  key=entity-key  [%question ~zod %root %q1]
  =/  job  (~(got by jobs.operating.st) key)
  =.  jobs.operating.st  (~(put by jobs.operating.st) key job(policy-version 1))
  =^  moves  core  (on-load:core !>([%4 st]))
  =/  settled  (need (peek-work core %question %root %q1))
  ;:  weld
    (expect-eq !>(~[/seer-request/question/q1/1]) !>((cancels moves)))
    (expect-eq !>(~) !>((requests moves)))
    (expect-eq !>([%failed %unknown]) !>([execution effect]:settled))
  ==
::
++  test-recreated-provider-work-ignores-old-wakes
  ^-  tang
  =/  core  core:connected-question
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%delete-card-question %q1])
  =.  core  (do core [%request-change %plan %library profile 'First' %.y])
  =.  core  (do core [%cancel-work [%change ~zod %root %plan]])
  =.  core  (do core [%delete-change %plan])
  =.  core  (at-time core (add fixed-now ~m1))
  =/  asked  (do core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Second' ~ 65.536 32.768])
  =/  planned  (do core [%request-change %plan %library profile 'Second' %.y])
  =/  at  (add fixed-now ~m3)
  =^  old-question  asked  (on-arvo:~(. asked %*(. bol now at)) (deadline-wire core %question %q1 1) wake)
  =^  old-plan  planned  (on-arvo:~(. planned %*(. bol now at)) (deadline-wire core %change %plan 1) wake)
  ;:  weld
    (expect-eq !>(~) !>((cancels old-question)))
    (expect-eq !>(~) !>((cancels old-plan)))
    (expect-eq !>(%working) !>(status:(~(got by questions:(peek-ai asked)) %q1)))
    (expect-eq !>(%working) !>(status:(~(got by changes:(peek-ai planned)) %plan)))
  ==
::
++  test-finished-after-deadline
  ^-  tang
  =/  due  (add fixed-now ~m3)
  =/  core  (when core:connected-question due)
  =^  reply  core  (on-arvo:core (request-wire core %question %q1 1) (finished 200 ~ (codex-answer 'Late' 1 1)))
  =/  question  (~(got by questions:(peek-ai core)) %q1)
  =/  job  (need (peek-work core %question %root %q1))
  =^  timer  core  (on-arvo:core (deadline-wire core %question %q1 1) wake)
  =/  plan  (finish-card-plan (when pending-card-plan due) %c1)
  =/  change  (~(got by changes:(peek-ai plan)) %plan)
  =/  planned  (need (peek-work plan %change %root %plan))
  =/  web  (web-source (do ag [%new-stack %s1 'Stack' ~]) %page 'https://example.com/a')
  =/  page  (when core.web (add fixed-now ~s20))
  =^  redirect  page  (on-arvo:page (request-wire page %context %page 1) (finished 302 ~[['Location' '/next']] ''))
  =/  source  (~(got by contexts:(peek-ai page)) %page)
  ;:  weld
    (expect-eq !>([%failed 'timeout' %unknown]) !>([status.question response.question effect.job]))
    (expect-eq !>([%failed 'timeout' %unknown]) !>([status.change response.change effect.planned]))
    (expect-eq !>([%failed 'timeout']) !>([status.source error.source]))
    (expect-eq !>(0) !>((lent (requests redirect))))
    (expect-eq !>(~) !>((cancels :(weld reply timer redirect))))
  ==
::
++  test-provider-timeout-receipts
  ^-  tang
  =/  check
    |=  [core=agent:gall kind=?(%question %change) id=@tas]
    ^-  tang
    =.  core  (when core (add fixed-now ~m3))
    =.  core  +:(on-arvo:core (deadline-wire core kind id 1) wake)
    =/  job  (need (peek-work core kind %root id))
    =/  receipts
      %+  skim  ~(val by receipts.operating:(saved core))
      |=  r=operation-receipt
      ?&(=(`[kind ~zod %root id] work.r) =(%timeout reason.r))
    =/  receipt  (snag 0 receipts)
    ;:  weld
      (expect-eq !>([%outcome-unknown %unknown `1]) !>([status effect attempt]:receipt))
      (expect-eq !>([effect.receipt `reason.receipt]) !>([effect stop-reason]:job))
    ==
  (weld (check core:connected-question %question %q1) (check pending-card-plan %change %plan))
::
++  test-provider-transport-uncertainty-survives-retry
  ^-  tang
  =/  check
    |=  [core=agent:gall kind=?(%question %change) id=@tas reply=sign-arvo reason=@tas]
    ^-  tang
    =.  core  +:(on-arvo:core (request-wire core kind id 1) reply)
    =/  job  (need (peek-work core kind %root id))
    =/  retry=action  ?:(=(%question kind) [%retry-card-question id] [%retry-change id])
    =.  core  (do core retry)
    =/  next  (need (peek-work core kind %root id))
    =/  receipts
      %+  skim  ~(val by receipts.operating:(saved core))
      |=  r=operation-receipt
      ?&(=(`[kind ~zod %root id] work.r) =(reason reason.r))
    =/  receipt  (snag 0 receipts)
    ;:  weld
      (expect-eq !>([%failed %unknown `reason]) !>([execution effect stop-reason]:job))
      (expect-eq !>([%outcome-unknown %unknown `1]) !>([status effect attempt]:receipt))
      (expect-eq !>([%running %none 2 ~]) !>([execution effect attempt stop-reason]:next))
    ==
  =/  question  core:connected-question
  =/  change  pending-card-plan
  ;:  weld
    (check question %question %q1 (finished 504 ~ '') %provider-unavailable)
    (check change %change %plan (finished 502 ~ '') %provider-unavailable)
    (check question %question %q1 cancelled %unreachable)
    (check change %change %plan (finished 200 ~ (crip (reap 262.145 'x'))) %output-limit)
  ==
::
::  A deadline on running work is an unknown outcome: the provider may
::  have executed, so the record says so and the request is cancelled.
::
++  test-deadline-fails-working-question-as-unknown
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =.  core  ~(. core %*(. bol now (add fixed-now ~m3)))
  =^  cards  core  (on-arvo:core (deadline-wire core %question %q1 1) wake)
  =/  question  (~(got by questions:(peek-ai core)) %q1)
  =/  job  (need (peek-work core %question %root %q1))
  ;:  weld
    (expect-eq !>(%failed) !>(status.question))
    (expect-eq !>('timeout') !>(response.question))
    (expect-eq !>(%failed) !>(execution.job))
    (expect-eq !>(%unknown) !>(effect.job))
    (expect-eq !>(`%timeout) !>(stop-reason.job))
    (expect-eq !>(%.y) !>((cancel-on cards (request-wire core %question %q1 1))))
    (expect-eq !>(~) !>((requests cards)))
  ==
::
::  The first saves ended in the operating record. Freeze the tuples,
::  including empty stacks, whose head also looks like the %0 tag.
::
++  test-reload-clears-legacy-event-state
  ^-  tang
  =/  control=*  [21 23 ~ ~ ~2025.1.1 ~ 0 22 ~ ~ ~ ~ [~ %blocked %work-not-found]]
  =/  old
    |=  tail=*
    :*  ~  ~  ~  ~  ~  ~  ~  ~  ~  ~  ~  ~
        11  ~  0
        [~ ~ ~ ~ ~ 0 0 0]
        [~ ~ ~ ~ ~ ~ ~ 0 0 0 0 0]
        ~  13  ~  ~  ~  ~  tail
    ==
  =/  v0  (old control)
  =/  v1  (old [~ 0 ~ control])
  =/  check
    |=  snapshot=*
    =/  core  +:(on-load:ag !>(snapshot))
    =/  st  (saved core)
    ;:  weld
      (expect-eq !>([21 23 ~2025.1.1 22]) !>([revision next-incarnation epoch catalog-revision]:operating.st))
      (expect-eq !>([11 13]) !>([catalog-serial shared-manifest-rev]:st))
      (expect-eq !>(~) !>(failure.operating.st))
      (expect-eq !>(rwkv-default) !>(rwkv.st))
    ==
  :(weld (check v0) (check [%0 v0]) (check v1) (check [%1 v1]))
::
::  A reload settles attempts whose deadline passed while the agent could
::  not receive wakes; an attempt still inside its window is untouched and
::  the late wake for the settled one is a no-op.
::
++  test-reload-settles-overdue-attempts
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =/  fresh  ~(. seer-agent bol)
  =^  early  fresh  (on-load:fresh on-save:core)
  =/  untouched  (~(got by questions:(peek-ai fresh)) %q1)
  =/  later  ~(. seer-agent %*(. bol now (add fixed-now ~h1)))
  =^  cards  later  (on-load:later on-save:core)
  =/  question  (~(got by questions:(peek-ai later)) %q1)
  =/  job  (need (peek-work later %question %root %q1))
  =/  settled  (saved later)
  =/  again  +:(on-load:later on-save:later)
  =^  late  later  (on-arvo:later (deadline-wire later %question %q1 1) wake)
  ;:  weld
    (expect-eq !>(%working) !>(status.untouched))
    (expect-eq !>(~) !>((cancels early)))
    (expect-eq !>(%failed) !>(status.question))
    (expect-eq !>('timeout') !>(response.question))
    (expect-eq !>(%unknown) !>(effect.job))
    (expect-eq !>(~) !>(changed.operating.settled))
    (expect-eq !>(settled) !>((saved again)))
    (expect-eq !>(%.y) !>((cancel-on cards (request-wire core %question %q1 1))))
    (expect-eq !>(~) !>((cancels late)))
  ==
::
++  test-delete-question-cancels-only-running-request
  ^-  tang
  =/  core  core:connected-question
  =/  wire  (request-wire core %question %q1 1)
  =/  answer  (finished 200 ~ (codex-answer 'Late' 1 1))
  =/  done  +:(on-arvo:core wire answer)
  =/  settled  (run done [%delete-card-question %q1])
  =^  deleted  core  (run core [%delete-card-question %q1])
  =.  core  +:(on-arvo:core wire answer)
  =/  job  (need (peek-work core %question %root %q1))
  ;:  weld
    (expect-eq !>(~) !>((cancels -.settled)))
    (expect-eq !>(~[wire]) !>((cancels deleted)))
    (expect-eq !>(%.n) !>((~(has by questions:(peek-ai core)) %q1)))
    (expect-eq !>([%cancelled %unknown]) !>([execution.job effect.job]))
  ==
::
++  test-cancel-work-refuses-open-capture
  ^-  tang
  =/  core  (do ag [%begin-capture %cap 'Capture' 'Goal' 'Source' 'Owner'])
  =/  cmd  (command-for core [%cancel-work [%capture ~zod %root %cap]])
  =.  core  (do-command core cmd)
  =/  job  (need (peek-work core %capture %root %cap))
  =/  session  (~(got by captures:(peek-ai core)) %cap)
  ;:  weld
    (expect-eq !>('blocked') !>((json-text (peek-receipt core cmd) 'status')))
    (expect-eq !>([%open %blocked]) !>([status.session execution.job]))
  ==
::
::  Cancelling running provider work cancels its request, records that the
::  provider may already have run, and fences the late answer.
::
++  test-cancel-work-fences-the-late-answer
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =/  cmd  (command-for core [%cancel-work [%question ~zod %root %q1]])
  =^  cards  core  (on-poke:core %seer-action !>(cmd))
  =/  receipt  (~(got by receipts.operating:(saved core)) [epoch.cmd operation.cmd])
  =/  result  (peek-receipt core cmd)
  =/  question  (~(got by questions:(peek-ai core)) %q1)
  =/  job  (need (peek-work core %question %root %q1))
  =^  late  core
    (on-arvo:core (request-wire core %question %q1 1) (finished 200 ~ '{"answer":"late","citations":[]}'))
  =/  after  (~(got by questions:(peek-ai core)) %q1)
  =/  repeat  (command-for core [%cancel-work [%question ~zod %root %q1]])
  =.  core  (do-command core repeat)
  =/  retried  (do core [%retry-card-question %q1])
  =/  next  (need (peek-work retried %question %root %q1))
  =/  url  (cat 3 '/apps/seer/activity?operation-id=' operation.cmd)
  =/  page  -:(get-blob retried owner url)
  =/  html  (trip q:(need data.page))
  ;:  weld
    (expect-eq !>([%cancel-work %ok %unknown `1]) !>([action status effect attempt]:receipt))
    (expect-eq !>('unknown') !>((json-text result 'effect')))
    (expect-eq !>([%running %none 2]) !>([execution effect attempt]:next))
    (expect-eq !>(result) !>((peek-receipt retried cmd)))
    (expect-eq !>(%.y) !>(?=(^ (find "Outcome uncertain" html))))
    (expect-eq !>(%.y) !>(?=(^ (find "An external request may have run" html))))
    (expect-eq !>(~[(request-wire core %question %q1 1)]) !>((cancels cards)))
    (expect-eq !>(%failed) !>(status.question))
    (expect-eq !>('cancelled') !>(response.question))
    (expect-eq !>(%cancelled) !>(execution.job))
    (expect-eq !>(%unknown) !>(effect.job))
    (expect-eq !>(`%cancelled) !>(stop-reason.job))
    (expect-eq !>(~) !>((passes late)))
    (expect-eq !>(%failed) !>(status.after))
    (expect-eq !>('cancelled') !>(response.after))
    (expect-eq !>('work-already-settled') !>((json-text (peek-receipt core repeat) 'reason')))
    (expect-eq !>('none') !>((json-text (peek-receipt core repeat) 'effect')))
  ==
++  test-output-over-cap-is-cancelled-and-named
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =^  small  core  (on-arvo:core (request-wire core %question %q1 1) (progress 1.000))
  =/  still-working  (~(got by questions:(peek-ai core)) %q1)
  =^  cards  core  (on-arvo:core (request-wire core %question %q1 1) (progress 262.145))
  =/  question  (~(got by questions:(peek-ai core)) %q1)
  =/  job  (need (peek-work core %question %root %q1))
  ;:  weld
    (expect-eq !>(~) !>((passes small)))
    (expect-eq !>(%working) !>(status.still-working))
    (expect-eq !>(%failed) !>(status.question))
    (expect-eq !>('output-limit') !>(response.question))
    (expect-eq !>([%failed %unknown `%output-limit]) !>([execution effect stop-reason]:job))
    (expect-eq !>(%.y) !>((cancel-on cards (request-wire core %question %q1 1))))
  ==
::
::  a body past its cap is refused whether it streams in or arrives
::  whole: an answer, a sign-in's user code, a token renewal and a
::  catalog that each arrive as one finished body over the cap, but
::  would otherwise parse, are not used
::
++  test-whole-body-over-cap-is-refused
  ^-  tang
  =/  padded
    |=  [fields=(list [@t json]) size=@ud]
    ^-  @t
    (en:json:html (pairs:enjs:format (snoc fields ['padding' s+(crip (reap size 'x'))])))
  =/  core  core:connected-question
  =^  ignored  core
    %+  on-arvo:core  (request-wire core %question %q1 1)
    (finished 200 ~ (codex-answer (crip (reap 270.000 'x')) 10 5))
  =/  question  (~(got by questions:(peek-ai core)) %q1)
  =^  ignored  core  (run core [%request-login %login-codex %codex])
  =^  ignored  core
    %+  on-arvo:core  (login-wire %login-codex %usercode 1)
    %^  finished  200  ~
    (padded ~[['device_auth_id' s+'dev-1'] ['user_code' s+'ABCD-EFGH'] ['interval' (numb:enjs:format 5)]] 70.000)
  =/  login  (~(got by (peek-logins core)) %login-codex)
  =^  imported  core
    (run core [%import-account %claude %oauth 'old-access' 'old-refresh' 'acct' `(add fixed-now ~m3) 'user:inference'])
  =^  ignored  core
    %+  on-arvo:core  /seer-renew/claude/1
    %^  finished  200  ~
    (padded ~[['access_token' s+'new-access'] ['refresh_token' s+'new-refresh'] ['expires_in' (numb:enjs:format 3.600)]] 70.000)
  =/  account  (~(got by (peek-accounts core)) %claude)
  =^  cards  core  (run core [%refresh-catalog %codex])
  =^  ignored  core
    %+  on-arvo:core  (need (wire-headed cards %seer-catalog))
    %^  finished  200  ~
    (padded ~[['data' a+~[(pairs:enjs:format ~[['id' s+'gpt-5-mini'] ['display_name' s+'GPT-5 mini']])]]] 1.100.000)
  ;:  weld
    (expect-eq !>([%failed 'output-limit']) !>([status response]:question))
    (expect-eq !>(%unknown) !>(effect:(need (peek-work core %question %root %q1))))
    (expect-eq !>(%failed) !>(status.login))
    (expect-eq !>('') !>(user-code.login))
    (expect-eq !>(`(add fixed-now ~m3)) !>(expires.account))
    (expect-eq !>(%.n) !>((~(has by models:(peek-ai core)) %codex-gpt-5-mini)))
  ==
::
++  test-fetch-octet-limit
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =^  ignored  core  (web-source core %page 'https://example.com/page')
  =/  finish
    |=  [code=@ud headers=header-list:http]
    ::  The stream ends in zero bytes, which the atom alone cannot count.
    =/  res=sign-arvo  [%iris %http-response %finished [code headers] `['text/plain' 131.073 'Text']]
    =^  cards  core  (on-arvo:core (request-wire core %context %page 1) res)
    =/  page  (~(got by contexts:(peek-ai core)) %page)
    [status.page error.page (lent (requests cards))]
  ;:  weld
    (expect-eq !>([%failed 'output-limit' 0]) !>((finish 200 ~)))
    (expect-eq !>([%failed 'output-limit' 0]) !>((finish 302 ~[['Location' '/other']])))
  ==
::
::  Web sources are fetched by the ship under its destination policy;
::  redirects are re-issued by the agent and html is reduced to text.
::
++  test-web-sources-are-fetched-under-destination-policy
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =^  local-cards  core  (web-source core %local 'http://localhost/x')
  =^  numeric-cards  core  (web-source core %numeric 'http://10.0.0.1/')
  =^  cards  core  (web-source core %public 'https://example.com/page')
  =/  request  (need (request-on cards (request-wire core %context %public 1)))
  =/  contexts  contexts:(peek-ai core)
  =/  query  %*(. read-query kind %context, context `[%stack ~zod %s1 ~], id `%public)
  =/  first  (peek-read core query)
  =^  moved  core  (on-arvo:core (request-wire core %context %public 1) (finished 301 ~[['Location' 'https://example.com/moved']] ''))
  =/  hop  (need (request-on moved (request-wire core %context %public 1)))
  =/  job  (need (peek-work core %context %root %public))
  =/  next  (peek-read core query(since `(json-text first 'watermark')))
  =/  hops
    %+  turn  (json-rows next 'contexts')
    |=(row=json (json-field (json-field row 'work') 'redirects'))
  =/  html
    '<html><head><title>Moved</title><script>track()</script></head><body><h1>Title</h1><p>Hello &amp; welcome</p></body></html>'
  =.  core  (do core [%rename-context-source %public 'Renamed during fetch'])
  =^  done  core  (on-arvo:core (request-wire core %context %public 1) (finished 200 ~[['content-type' 'text/html; charset=utf-8']] html))
  =/  source  (~(got by contexts:(peek-ai core)) %public)
  =/  text  (snapshot-text core (need snapshot.source))
  ;:  weld
    (expect-eq !>(~) !>((requests local-cards)))
    (expect-eq !>(~) !>((requests numeric-cards)))
    (expect-eq !>(%failed) !>(status:(~(got by contexts) %local)))
    (expect-eq !>('private-host') !>(error:(~(got by contexts) %local)))
    (expect-eq !>(%failed) !>(status:(~(got by contexts) %numeric)))
    (expect-eq !>('ip-literal') !>(error:(~(got by contexts) %numeric)))
    (expect-eq !>(%working) !>(status:(~(got by contexts) %public)))
    (expect-eq !>(1) !>(attempt:(~(got by contexts) %public)))
    (expect-eq !>(%'GET') !>(method.request))
    (expect-eq !>('https://example.com/page') !>(url.request))
    (expect-eq !>(`(add fixed-now ~s20)) !>((wait-on cards (deadline-wire core %context %public 1))))
    (expect-eq !>(%'GET') !>(method.hop))
    (expect-eq !>('https://example.com/moved') !>(url.hop))
    (expect-eq !>(1) !>(redirects.job))
    (expect-eq !>('ok') !>((json-text next 'status')))
    (expect-eq !>(~[n+'1']) !>(hops))
    (expect-eq !>(`'https://example.com/moved') !>(external.job))
    (expect-eq !>('Renamed during fetch') !>(label.source))
    (expect-eq !>(%ready) !>(status.source))
    (expect-eq !>('') !>(error.source))
    (expect-eq !>(%.y) !>(?=(^ (find "Title" text))))
    (expect-eq !>(%.y) !>(?=(^ (find "Hello & welcome" text))))
    (expect-eq !>(~) !>((find "track" text)))
    (expect-eq !>(~) !>((find "<" text)))
    (expect-eq !>(~) !>((requests done)))
  ==
::
++  test-web-fetch-failures-are-named
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =/  source-of  |=([c=agent:gall id=@tas] (~(got by contexts:(peek-ai c)) id))
  =/  outcome  |=([c=agent:gall id=@tas] =/(s (source-of c id) [status.s error.s]))
  =^  ignored  core  (web-source core %bounce 'https://example.com/bounce')
  =^  ignored  core  (on-arvo:core (request-wire core %context %bounce 1) (finished 302 ~[['location' 'http://localhost/secret']] ''))
  =/  bounced  (outcome core %bounce)
  =^  ignored  core  (web-source core %relative 'https://example.com/relative')
  =^  ignored  core  (on-arvo:core (request-wire core %context %relative 1) (finished 302 ~[['location' 'elsewhere']] ''))
  =/  relative  (outcome core %relative)
  =^  ignored  core  (web-source core %loop 'https://example.com/loop')
  =.  core
    =/  hops=@ud  6
    |-
    ?:  =(0 hops)  core
    =^  ignored  core  (on-arvo:core (request-wire core %context %loop 1) (finished 301 ~[['location' 'https://example.com/loop']] ''))
    $(hops (dec hops))
  =/  looped  (outcome core %loop)
  =^  ignored  core  (web-source core %missing 'https://example.com/missing')
  =^  ignored  core  (on-arvo:core (request-wire core %context %missing 1) (finished 404 ~ 'nothing'))
  =/  missing  (outcome core %missing)
  =^  retried  core  (run core [%retry-context-source %missing])
  =/  retrying  (source-of core %missing)
  =^  ignored  core  (on-arvo:core (request-wire core %context %missing 2) (finished 503 ~ 'down'))
  =/  down  (outcome core %missing)
  =^  ignored  core  (web-source core %slow 'https://example.com/slow')
  =^  slow-cards  core  (on-arvo:core (deadline-wire core %context %slow 1) wake)
  =/  slow  (outcome core %slow)
  =^  ignored  core  (web-source core %big 'https://example.com/big')
  =^  big-cards  core  (on-arvo:core (request-wire core %context %big 1) (progress 131.073))
  =/  big  (outcome core %big)
  =^  ignored  core  (web-source core %gone 'https://example.com/gone')
  =^  ignored  core  (on-arvo:core (request-wire core %context %gone 1) cancelled)
  =/  gone  (outcome core %gone)
  =^  ignored  core  (web-source core %empty 'https://example.com/empty')
  =^  ignored  core  (on-arvo:core (request-wire core %context %empty 1) (finished 200 ~[['content-type' 'text/html']] '<html><script>only()</script></html>'))
  =/  empty  (outcome core %empty)
  ;:  weld
    (expect-eq !>([%failed 'destination-rejected']) !>(bounced))
    (expect-eq !>([%failed 'invalid-redirect']) !>(relative))
    (expect-eq !>([%failed 'redirect-limit']) !>(looped))
    (expect-eq !>(5) !>(redirects:(need (peek-work core %context %root %loop))))
    (expect-eq !>([%failed 'fetch-failed']) !>(missing))
    (expect-eq !>(%working) !>(status.retrying))
    (expect-eq !>(2) !>(attempt.retrying))
    (expect-eq !>(%.y) !>(?=(^ (request-on retried (request-wire core %context %missing 2)))))
    (expect-eq !>([%failed 'provider-unavailable']) !>(down))
    (expect-eq !>([%failed 'timeout']) !>(slow))
    (expect-eq !>(%.y) !>((cancel-on slow-cards (request-wire core %context %slow 1))))
    (expect-eq !>([%failed 'output-limit']) !>(big))
    (expect-eq !>(%.y) !>((cancel-on big-cards (request-wire core %context %big 1))))
    (expect-eq !>([%failed 'unreachable']) !>(gone))
    (expect-eq !>([%failed 'fetch-failed']) !>(empty))
  ==
::
++  test-context-source-scry
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =/  id  (@tas '1note')
  =.  core  (do core [%add-context-source id [%stack ~zod %s1 ~] %note 'Note' '' 'Evidence'])
  =/  lookup
    |=  key=@tas
    ^-  (unit context-source)
    =/  res  (on-peek:core /x/context-source/[key])
    ?>  ?=([~ ~ %noun *] res)
    (need ((soft ,(unit context-source)) q.q.u.u.res))
  =/  found  (mole |.((need (lookup id))))
  ;:  weld
    (expect-eq !>(`[id %ready 'Note']) !>((bind found |=(s=context-source [id.s status.s label.s]))))
    (expect-eq !>(`~) !>((mole |.((lookup (@tas '2missing'))))))
  ==
::
++  test-numbered-work-reads
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =/  id  (@tas '1web')
  =^  ignored  core  (web-source core id 'https://example.com/a')
  =/  job  (mole |.((need (peek-work core %context %root id))))
  =/  version  (mole |.((need (peek-version core %context ~zod %root id))))
  =/  op=state-operation  [%create-stack %other '' 'Another' '' '' '' '' '']
  =/  fences=(list entity-precondition)  ~[[[%stack ~zod %root %other] ~ %.y %.n]]
  =/  plan  (@tas '2plan')
  =.  core  (do core [%propose-change plan 'Create' 'Stack' ~[op] fences])
  =/  preview
    %-  mole
    |.
    =/  value  (peek-noun core /x/preview-change/[plan]/[(scot %ud 32.768)])
    (json-text (need ((soft json) value)) 'status')
  ;:  weld
    (expect-eq !>(`%running) !>((bind job |=(w=work-record execution.w))))
    (expect-eq !>(`%.y) !>((bind version |=(v=entity-version present.v))))
    (expect-eq !>(`'ok') !>(preview))
  ==
::
::  a work id need not parse as a symbol: the reply to a web source
::  named 1web settles it, and so does the deadline of one named 2web
::
++  test-work-ids-need-not-be-symbols
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =/  fetched  (@tas '1web')
  =/  slow  (@tas '2web')
  =^  ignored  core  (web-source core fetched 'https://example.com/a')
  =^  ignored  core  (web-source core slow 'https://example.com/b')
  =^  ignored  core
    %+  on-arvo:core  (request-wire core %context fetched 1)
    (finished 200 ~[['content-type' 'text/plain']] 'Hello')
  =^  ignored  core  (on-arvo:core (deadline-wire core %context slow 1) wake)
  =/  outcome
    |=  id=@tas
    =/  source  (~(got by contexts:(peek-ai core)) id)
    [status.source error.source]
  ;:  weld
    (expect-eq !>([%ready '']) !>((outcome fetched)))
    (expect-eq !>([%failed 'timeout']) !>((outcome slow)))
  ==
::
::  Codex sign-in is the device flow, run entirely by the ship: usercode,
::  self-polling, exchange, and an account slot whose secrets no read shows.
::
++  test-codex-device-flow-runs-on-the-ship
  ^-  tang
  =/  core  ag
  =^  cards  core  (run core [%request-login %login-codex %codex])
  =/  usercode  (need (request-on cards (login-wire %login-codex %usercode 1)))
  =/  working  (~(got by (peek-logins core)) %login-codex)
  =^  challenged  core
    (on-arvo:core (login-wire %login-codex %usercode 1) (finished 200 ~ '{"device_auth_id":"dev-1","user_code":"ABCD-EFGH","interval":5}'))
  =/  challenge  (~(got by (peek-logins core)) %login-codex)
  =.  core  (when core (add fixed-now ~s5))
  =^  polled  core  (on-arvo:core (poll-wire %login-codex 1) wake)
  =/  first  (need (wire-headed polled %seer-login))
  =/  poll  (need (request-on polled first))
  =^  duplicate  core  (on-arvo:core (poll-wire %login-codex 1) wake)
  =^  pending  core  (on-arvo:core first (finished 202 ~ '{"status":"pending"}'))
  =/  early  (on-arvo:core (poll-wire %login-codex 1) wake)
  =.  core  (when core (add fixed-now ~s10))
  =^  polled-again  core  (on-arvo:core (poll-wire %login-codex 1) wake)
  =/  second  (need (wire-headed polled-again %seer-login))
  =/  active  (saved core)
  =/  stale  (on-arvo:core first (finished 202 ~ ''))
  =/  challenges  %*(. read-query kind %login, status `%challenge)
  =/  pending-page  (peek-read core challenges)
  =/  prior  operating:(saved core)
  =/  rejected
    (on-arvo:core second (finished 200 ~ '{"authorization_code":"","code_verifier":"ver-1"}'))
  =/  failed  (~(got by (peek-logins +.rejected)) %login-codex)
  =^  coded  core
    (on-arvo:core second (finished 200 ~ '{"authorization_code":"code-1","code_verifier":"ver-1"}'))
  =/  exchanging  (~(got by (peek-logins core)) %login-codex)
  =/  resumed  (peek-read core challenges(since `(json-text pending-page 'watermark')))
  =/  working-page  (peek-read core challenges(status `%working))
  ::  Before the poll transition was tracked, the saved login had
  ::  advanced to exchange but the operating record still held challenge.
  ::  Index repair leaves the job's earlier update time intact.
  =/  current  (saved core)
  =/  stored  (~(got by logins.current) %login-codex)
  =/  restored  (on-load:core !>([%3 current(operating prior)]))
  =/  resumed-old  (peek-read +.restored challenges(since `(json-text pending-page 'watermark')))
  =/  working-old  (peek-read +.restored challenges(status `%working))
  =/  repaired  (saved +.restored)
  =/  exchange  (need (request-on coded (login-wire %login-codex %exchange 1)))
  =/  form  (trip q:(need body.exchange))
  =^  granted  core  (on-arvo:core (login-wire %login-codex %exchange 1) (finished 200 ~ codex-token-body))
  =/  done  (~(got by (peek-logins core)) %login-codex)
  =/  account  (~(got by (peek-accounts core)) %codex)
  =/  catalog  (need (wire-headed granted %seer-catalog))
  =/  catalog-request  (need (request-on granted catalog))
  =/  context  (trip (en:json:html (peek-context core)))
  =/  signed-in-page  -:(send core owner %'GET' '/apps/seer/settings' ~ ~)
  =/  signed-out  (do-noun core [%clear-account %codex])
  =/  signed-out-page  -:(send signed-out owner %'GET' '/apps/seer/settings' ~ ~)
  ;:  weld
    (expect-eq !>(%'POST') !>(method.usercode))
    (expect-eq !>(codex-usercode-url:oa) !>(url.usercode))
    (expect-eq !>(%working) !>(status.working))
    (expect-eq !>(1) !>(attempt.working))
    (expect-eq !>(`(add fixed-now login-window:oa)) !>(deadline.working))
    (expect-eq !>(`(add fixed-now login-window:oa)) !>((wait-on cards (login-deadline-wire %login-codex 1))))
    (expect-eq !>(%challenge) !>(status.challenge))
    (expect-eq !>(codex-device-page:oa) !>(auth-url.challenge))
    (expect-eq !>('ABCD-EFGH') !>(user-code.challenge))
    (expect-eq !>('') !>(device-id.challenge))
    (expect-eq !>(5) !>(interval.challenge))
    (expect-eq !>(`(add fixed-now ~s5)) !>((wait-on challenged (poll-wire %login-codex 1))))
    (expect-eq !>(codex-poll-url:oa) !>(url.poll))
    (expect-eq !>(`'dev-1') !>((get-string:net (body-json poll) 'device_auth_id')))
    (expect-eq !>(`'ABCD-EFGH') !>((get-string:net (body-json poll) 'user_code')))
    (expect-eq !>(0) !>((lent (requests duplicate))))
    (expect-eq !>(`(add fixed-now ~s10)) !>((wait-on pending (poll-wire %login-codex 1))))
    (expect-eq !>(~) !>((requests -.early)))
    (expect-eq !>(%.n) !>(=(first second)))
    (expect-eq !>(~) !>((waits -.stale)))
    (expect-eq !>(active) !>((saved +.stale)))
    (expect-eq !>(0) !>((lent (requests -.rejected))))
    (expect-eq !>([%failed 'invalid-login-challenge']) !>([status.failed message.failed]))
    (expect-eq !>(%working) !>(status.exchanging))
    (expect-eq !>(1) !>((lent (json-rows pending-page 'logins'))))
    (expect-eq !>('ok') !>((json-text resumed 'status')))
    (expect-eq !>(~) !>((json-rows resumed 'logins')))
    (expect-eq !>(1) !>((lent (json-rows working-page 'logins'))))
    (expect-eq !>('ok') !>((json-text resumed-old 'status')))
    (expect-eq !>(1) !>((lent (json-rows working-old 'logins'))))
    (expect-eq !>((passes -:on-init:ag)) !>((passes -.restored)))
    (expect-eq !>(%.y) !>(=(current(jobs.operating jobs.prior) repaired)))
    (expect-eq !>(%.y) !>(=(repaired (saved (load-state repaired)))))
    (expect-eq !>('') !>(verifier.exchanging))
    (expect-eq !>(%.y) !>(?&(=('' device-id.stored) =('' verifier.stored))))
    (expect-eq !>(`%exchange) !>(inflight.stored))
    (expect-eq !>(deadline.challenge) !>(deadline.stored))
    (expect-eq !>(codex-token-url:oa) !>(url.exchange))
    (expect-eq !>(%.y) !>(?=(^ (find "code=code-1" form))))
    (expect-eq !>(%.y) !>(?=(^ (find "code_verifier=ver-1" form))))
    (expect-eq !>(+(receipt-count.operating.current)) !>(receipt-count.operating:(saved core)))
    (expect-eq !>(%done) !>(status.done))
    (expect-eq !>('') !>(auth-url.done))
    (expect-eq !>('') !>(user-code.done))
    (expect-eq !>(~) !>(deadline.done))
    (expect-eq !>(`(list @t)`~['login-codex']) !>((form-values signed-in-page "login-id")))
    (expect-eq !>(%oauth) !>(method.account))
    (expect-eq !>('acct-1') !>(account.account))
    (expect-eq !>(`in-one-hour) !>(expires.account))
    (expect-eq !>(%.n) !>(renewing.account))
    (expect-eq !>(codex-catalog-oauth:net) !>(url.catalog-request))
    (expect-eq !>(`'acct-1') !>((header:net header-list.catalog-request 'chatgpt-account-id')))
    (expect-eq !>(`(cat 3 'Bearer ' account-jwt:tokens)) !>((header:net header-list.catalog-request 'authorization')))
    (expect-eq !>(~) !>((find (trip account-jwt:tokens) context)))
    (expect-eq !>(~) !>((find "codex-refresh-1" context)))
    (expect-eq !>(~) !>((peek-accounts signed-out)))
    (expect-eq !>(`(list @t)`~) !>((form-values signed-out-page "login-id")))
    (expect-eq !>(%.y) !>((lien (form-values signed-out-page "provider") |=(p=@t =('codex' p)))))
  ==
::
++  test-reload-recovers-missed-device-poll
  ^-  tang
  =/  core  (do ag [%request-login %login-codex %codex])
  =.  core
    +:(on-arvo:core (login-wire %login-codex %usercode 1) (finished 200 ~ '{"device_auth_id":"dev","user_code":"ABCD","interval":5}'))
  =/  early  (on-load:ag on-save:core)
  =/  due  (when ag (add fixed-now ~s6))
  =^  moves  due  (on-load:due on-save:core)
  =/  poll  (need (wire-headed moves %seer-login))
  =/  repeated  (on-load:due on-save:due)
  =/  delayed  (on-arvo:due (poll-wire %login-codex 1) wake)
  =/  st  (saved due)
  =/  req  (~(got by logins.st) %login-codex)
  =/  old  st(logins (~(put by logins.st) %login-codex req(inflight `%poll)))
  =/  legacy  +:(on-load:due !>([%4 old]))
  =/  resumed  (on-arvo:legacy (login-wire %login-codex %poll 1) (finished 202 ~ ''))
  =^  pending  due  (on-arvo:due poll (finished 202 ~ ''))
  =/  waiting  (on-load:due on-save:due)
  =/  late  (when ag (add fixed-now login-window:oa))
  =/  expired  (on-load:late on-save:core)
  ;:  weld
    (expect-eq !>(~) !>((requests -.early)))
    (expect-eq !>(1) !>((lent (requests moves))))
    (expect-eq !>(codex-poll-url:oa) !>(url:(need (request-on moves poll))))
    (expect-eq !>(~) !>((requests :(weld -.repeated -.delayed -.waiting -.expired))))
    (expect-eq !>(`(add fixed-now ~s11)) !>((wait-on pending (poll-wire %login-codex 1))))
    (expect-eq !>((waits pending)) !>((waits -.resumed)))
    (expect-eq !>(%failed) !>(status:(~(got by (peek-logins +.expired)) %login-codex)))
  ==
::
::  A device challenge dies at its deadline; a late poll answer cannot
::  revive it, and a retry starts a new attempt. Only a request that is
::  actually in flight is cancelled: iris rejects any other cancel.
::
++  test-codex-challenge-expires-and-cancels
  ^-  tang
  =/  core  ag
  =.  core  (do core [%request-login %login-codex %codex])
  =^  ignored  core
    (on-arvo:core (login-wire %login-codex %usercode 1) (finished 200 ~ '{"device_auth_id":"dev-1","user_code":"ABCD-EFGH","interval":5}'))
  =.  core  (when core (add fixed-now ~s5))
  =^  polling  core  (on-arvo:core (poll-wire %login-codex 1) wake)
  =/  poll  (need (wire-headed polling %seer-login))
  =^  expired-cards  core
    (on-arvo:(when core (add fixed-now login-window:oa)) (login-deadline-wire %login-codex 1) wake)
  =/  expired  (~(got by (peek-logins core)) %login-codex)
  =^  late  core
    (on-arvo:core poll (finished 200 ~ '{"authorization_code":"code-1","code_verifier":"ver-1"}'))
  =/  still-expired  (~(got by (peek-logins core)) %login-codex)
  =^  retried  core  (run core [%retry-login %login-codex])
  =/  again  (~(got by (peek-logins core)) %login-codex)
  =^  cancel-cards  core  (run core [%cancel-login %login-codex])
  =/  cancelled-login  (~(got by (peek-logins core)) %login-codex)
  =.  core  (do core [%cancel-login %login-codex])
  ;:  weld
    (expect-eq !>(%failed) !>(status.expired))
    (expect-eq !>('expired') !>(message.expired))
    (expect-eq !>('') !>(user-code.expired))
    (expect-eq !>(~) !>(deadline.expired))
    (expect-eq !>(~[poll]) !>((cancels expired-cards)))
    (expect-eq !>(~) !>((passes late)))
    (expect-eq !>(%failed) !>(status.still-expired))
    (expect-eq !>(%working) !>(status.again))
    (expect-eq !>(2) !>(attempt.again))
    (expect-eq !>(%.y) !>(?=(^ (request-on retried (login-wire %login-codex %usercode 2)))))
    (expect-eq !>(%failed) !>(status.cancelled-login))
    (expect-eq !>('cancelled') !>(message.cancelled-login))
    (expect-eq !>(~[(login-wire %login-codex %usercode 2)]) !>((cancels cancel-cards)))
    (expect-eq !>(~) !>((peek-logins core)))
    (expect-eq !>(~) !>((peek-accounts core)))
  ==
::
++  test-live-login-id-is-reserved
  ^-  tang
  =/  core  (do ag [%request-login %signin %codex])
  =/  collision  (command-for core [%request-login %signin %claude])
  =.  core  (do-command core collision)
  =/  login  (~(got by (peek-logins core)) %signin)
  =/  other  (do core [%request-login %separate %claude])
  =/  second  (~(get by (peek-logins other)) %separate)
  ;:  weld
    (expect-eq !>('blocked') !>((json-text (peek-receipt core collision) 'status')))
    (expect-eq !>([%codex %working]) !>([provider status]:login))
    (expect-eq !>(`%challenge) !>((bind second |=(req=login-request status.req))))
  ==
::
::  a sign-in under an id the last one used starts at attempt 1 again,
::  so the earlier sign-in's deadline timer names it too. that wake
::  leaves it working; its own deadline expires it
::
++  test-earlier-sign-in-timer-spares-the-next
  ^-  tang
  =/  core  (do ag [%request-login %login-codex %codex])
  =/  first  (need deadline:(~(got by (peek-logins core)) %login-codex))
  =.  core  (do core [%cancel-login %login-codex])
  =.  core  (at-time core (add fixed-now ~m10))
  =.  core  (do core [%request-login %login-codex %codex])
  =/  second  (~(got by (peek-logins core)) %login-codex)
  =^  ignored  core  (on-arvo:(when core first) (login-deadline-wire %login-codex 1) wake)
  =/  spared  (~(got by (peek-logins core)) %login-codex)
  =^  ignored  core
    (on-arvo:(when core (need deadline.second)) (login-deadline-wire %login-codex 1) wake)
  =/  expired  (~(got by (peek-logins core)) %login-codex)
  ;:  weld
    (expect-eq !>(1) !>(attempt.second))
    (expect-eq !>(%working) !>(status.spared))
    (expect-eq !>([%failed 'expired']) !>([status message]:expired))
  ==
::
++  test-account-change-fences-login-exchange
  ^-  tang
  =/  core  (connect ag %claude)
  =.  core  (do core [%request-login %other %codex])
  =/  other  (~(got by (peek-logins core)) %other)
  =/  start=action  [%request-login %login-claude %claude]
  =/  keys  (pkce:oa eny:bol)
  =/  submit=action  [%submit-login-code %login-claude (rap 3 'code-1#' state.keys ~)]
  =/  challenge  (do core start)
  =/  working  (do challenge submit)
  =/  wire  (login-wire %login-claude %exchange 1)
  =/  grant  (finished 200 ~ claude-token-body)
  =/  clear=action  [%clear-account %claude]
  =/  replace=action  [%import-account %claude %api-key 'replacement' '' 'b' ~ '']
  =/  cleared  (run working clear)
  =/  replaced  (run working replace)
  =/  late  +:(on-arvo:+:cleared wire grant)
  =/  overwritten  +:(on-arvo:+:replaced wire grant)
  =/  normal  +:(on-arvo:working wire grant)
  =/  restarted  (do (do +.cleared start) submit)
  =.  restarted  +:(on-arvo:restarted wire grant)
  =/  fresh  +:(on-arvo:restarted (login-wire %login-claude %exchange 2) grant)
  =/  login  |=(c=agent:gall (~(got by (peek-logins c)) %login-claude))
  =/  result
    |=  c=agent:gall
    [status:(login c) account:(~(got by (peek-accounts c)) %claude)]
  ;:  weld
    (expect-eq !>(~[wire]) !>((cancels -.cleared)))
    (expect-eq !>(~[wire]) !>((cancels -.replaced)))
    (expect-eq !>([%failed 'account-changed' ~]) !>([status message inflight]:(login late)))
    (expect-eq !>(%failed) !>(execution:(need (peek-work late %login %root %login-claude))))
    (expect-eq !>(%.n) !>((~(has by (peek-accounts late)) %claude)))
    (expect-eq !>([%failed 'b']) !>((result overwritten)))
    (expect-eq !>(%failed) !>(status:(login (do challenge clear))))
    (expect-eq !>(other) !>((~(got by (peek-logins overwritten)) %other)))
    (expect-eq !>([%done 'user-1']) !>((result normal)))
    (expect-eq !>((login normal)) !>((login (do normal clear))))
    (expect-eq !>(%working) !>(status:(login restarted)))
    (expect-eq !>([%done 'user-1']) !>((result fresh)))
  ==
::
++  test-login-exchange-last-receipt
  ^-  tang
  =/  core  (do ag [%request-login %login-claude %claude])
  =/  keys  (pkce:oa eny:bol)
  =.  core  (do core [%submit-login-code %login-claude (rap 3 'code-1#' state.keys ~)])
  =/  manual  (do core [%import-account %claude %api-key 'opaque' '' 'manual' ~ ''])
  =/  st  (saved core)
  =.  core  (load-state st(receipt-count.operating 4.095))
  =/  reply  (finished 200 ~ claude-token-body)
  =/  stale  +:(on-arvo:core (login-wire %login-claude %exchange 2) reply)
  =.  core  +:(on-arvo:core (login-wire %login-claude %exchange 1) reply)
  =/  job  (need (peek-work core %login %root %login-claude))
  =/  control  operating:(saved core)
  =/  imports
    %+  skim  ~(val by receipts.control)
    |=(r=operation-receipt =(%import-account action.r))
  ?>  ?=([* ~] imports)
  =/  receipt  i.imports
  ;:  weld
    (expect-eq !>(%api-key) !>(method:(~(got by (peek-accounts manual)) %claude)))
    (expect-eq !>(%working) !>(status:(~(got by (peek-logins manual)) %login-claude)))
    (expect-eq !>(~) !>((peek-accounts stale)))
    (expect-eq !>(%oauth) !>(method:(~(got by (peek-accounts core)) %claude)))
    (expect-eq !>(%done) !>(status:(~(got by (peek-logins core)) %login-claude)))
    (expect-eq !>(%succeeded) !>(execution.job))
    (expect-eq !>(4.096) !>(receipt-count.control))
    (expect-eq !>(+(revision.operating.st)) !>(revision.control))
    (expect-eq !>([%ok `1 1]) !>([status.receipt attempt.receipt (lent after.receipt)]))
    (expect-eq !>(`[%login ~zod %root %login-claude]) !>(work.receipt))
  ==
::
++  test-late-login-completion
  ^-  tang
  =/  core  (do ag [%request-login %login-claude %claude])
  =/  deadline  (add fixed-now login-window:oa)
  =/  keys  (pkce:oa eny:bol)
  =/  submit=action  [%submit-login-code %login-claude (rap 3 'code-1#' state.keys ~)]
  =/  [sent=(list card:agent:gall) rejected=agent:gall]  (run (when core deadline) submit)
  =/  working  (do core submit)
  =/  [moves=(list card:agent:gall) late=agent:gall]
    (on-arvo:(when working deadline) (login-wire %login-claude %exchange 1) (finished 200 ~ claude-token-body))
  =/  result
    |=  c=agent:gall
    =/  login  (~(got by (peek-logins c)) %login-claude)
    [status.login message.login (~(has by (peek-accounts c)) %claude)]
  ;:  weld
    (expect-eq !>([%failed 'expired' %.n]) !>((result rejected)))
    (expect-eq !>(0) !>((lent (requests sent))))
    (expect-eq !>([%failed 'expired' %.n]) !>((result late)))
    (expect-eq !>(0) !>((lent (requests moves))))
    (expect-eq !>(~) !>((cancels moves)))
  ==
::
::  Claude sign-in is the paste-back flow: the ship holds the verifier and
::  state, rejects a code pasted with the wrong state, and exchanges the
::  right one itself.
::
++  test-claude-paste-back-verifies-state
  ^-  tang
  =/  core  ag
  =^  cards  core  (run core [%request-login %login-claude %claude])
  =/  challenge  (~(got by (peek-logins core)) %login-claude)
  =/  keys  (pkce:oa eny:bol)
  =/  link  (trip auth-url.challenge)
  =/  rejected
    |=  pasted=@t
    =^  sent  core  (run core [%submit-login-code %login-claude pasted])
    =/  login  (~(got by (peek-logins core)) %login-claude)
    [status.login (lent (requests sent))]
  =/  wrong  (command-for core [%submit-login-code %login-claude 'code-1#not-the-state'])
  =.  core  (do-command core wrong)
  =/  still  (~(got by (peek-logins core)) %login-claude)
  =^  exchanging  core  (run core [%submit-login-code %login-claude (rap 3 'code-1#' state.keys ~)])
  =/  working  (~(got by (peek-logins core)) %login-claude)
  =/  stored  (~(got by logins:(saved core)) %login-claude)
  =/  exchange  (need (request-on exchanging (login-wire %login-claude %exchange 1)))
  =/  body  (body-json exchange)
  =^  granted  core  (on-arvo:core (login-wire %login-claude %exchange 1) (finished 200 ~ claude-token-body))
  =/  done  (~(got by (peek-logins core)) %login-claude)
  =/  account  (~(got by (peek-accounts core)) %claude)
  =/  context  (trip (en:json:html (peek-context core)))
  ;:  weld
    (expect-eq !>(~) !>((requests cards)))
    (expect-eq !>(%challenge) !>(status.challenge))
    (expect-eq !>(1) !>(attempt.challenge))
    (expect-eq !>(claude-authorize-url:oa) !>((crip (scag (lent (trip claude-authorize-url:oa)) link))))
    (expect-eq !>(%.y) !>(?=(^ (find (weld "code_challenge=" (trip challenge.keys)) link))))
    (expect-eq !>(%.y) !>(?=(^ (find (weld "state=" (trip state.keys)) link))))
    (expect-eq !>('') !>(user-code.challenge))
    (expect-eq !>('') !>(verifier.challenge))
    (expect-eq !>('') !>(nonce.challenge))
    (expect-eq !>(`(add fixed-now login-window:oa)) !>(deadline.challenge))
    (expect-eq !>([%challenge 0]) !>((rejected 'without-state')))
    (expect-eq !>([%challenge 0]) !>((rejected 'empty-state#')))
    (expect-eq !>([%challenge 0]) !>((rejected (cat 3 '#' state.keys))))
    (expect-eq !>([%challenge 0]) !>((rejected '   ')))
    (expect-eq !>('invalid') !>((json-text (peek-receipt core wrong) 'status')))
    (expect-eq !>('invalid-login-state') !>((json-text (peek-receipt core wrong) 'reason')))
    (expect-eq !>(%challenge) !>(status.still))
    (expect-eq !>(%working) !>(status.working))
    (expect-eq !>('') !>(pasted-code.working))
    (expect-eq !>(%.y) !>(?&(=('' pasted-code.stored) =('' verifier.stored) =('' nonce.stored))))
    (expect-eq !>(`%exchange) !>(inflight.stored))
    (expect-eq !>(deadline.challenge) !>(deadline.stored))
    (expect-eq !>(claude-token-url:oa) !>(url.exchange))
    (expect-eq !>(`'code-1') !>((get-string:net body 'code')))
    (expect-eq !>(`state.keys) !>((get-string:net body 'state')))
    (expect-eq !>(`verifier.keys) !>((get-string:net body 'code_verifier')))
    (expect-eq !>(%done) !>(status.done))
    (expect-eq !>('') !>(auth-url.done))
    (expect-eq !>(%oauth) !>(method.account))
    (expect-eq !>('user-1') !>(account.account))
    (expect-eq !>(`in-one-hour) !>(expires.account))
    (expect-eq !>('user:inference') !>(scopes.account))
    (expect-eq !>(~) !>((find "sk-ant-oat01-access" context)))
    (expect-eq !>(~) !>((find "sk-ant-ort01-refresh" context)))
    (expect-eq !>(~) !>((find (trip verifier.keys) context)))
  ==
::
++  test-retry-before-provider-dispatch
  ^-  tang
  =/  failed  +:(on-arvo:core:connected-question (request-wire core:connected-question %question %q1 1) (finished 503 ~ 'down'))
  =/  previous  (need (peek-work failed %question %root %q1))
  =/  failures
    %+  skim  ~(val by receipts.operating:(saved failed))
    |=(r=operation-receipt =(%fail-card-question action.r))
  =/  queued  (do (do failed [%clear-account %codex]) [%retry-card-question %q1])
  =/  profile  (~(got by models:(peek-ai failed)) %codex-test)
  =/  other  (do failed [%ask-card %q2 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =.  other  +:(on-arvo:other (request-wire other %question %q2 1) (finished 200 ~ (codex-answer 'Saved' 1 1)))
  =^  moves  other  (run other [%retry-card-question %q1])
  =/  check
    |=  core=agent:gall
    ^-  tang
    =/  ai  (peek-ai core)
    =/  question  (~(got by questions.ai) %q1)
    =/  packet  (~(got by packets.evidence.ai) (need packet.question))
    =/  job  (need (peek-work core %question %root %q1))
    ;:  weld
      (expect-eq !>(%.n) !>(=(packet.previous packet.job)))
      (expect-eq !>([packet.question `prompt-digest.packet]) !>([packet packet-digest]:job))
      (expect-eq !>([attempt.question ~ %.n 0]) !>([attempt deadline retryable invocations]:job))
    ==
  =/  waiting  (need (peek-work queued %question %root %q1))
  =/  reused  (need (peek-work other %question %root %q1))
  ;:  weld
    (expect-eq !>([%blocked %none]) !>([status effect]:(snag 0 failures)))
    (check queued)
    (check other)
    (expect-eq !>([%queued %context-frozen]) !>([execution checkpoint]:waiting))
    (expect-eq !>([%succeeded %result-published]) !>([execution checkpoint]:reused))
    (expect-eq !>('Saved') !>(response:(~(got by questions:(peek-ai other)) %q1)))
    (expect-eq !>(~) !>((requests moves)))
  ==
::
::  the answer arrives after the duplicate was queued. only the next
::  distinct question should take the newly freed provider slot.
::
++  test-queued-question-reuses-answer
  ^-  tang
  =/  core  core:connected-question
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =^  queued  core  (run core [%ask-card %q2 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  pending  (need (peek-work core %question %root %q2))
  =.  core  (when core (add fixed-now ~s1))
  =.  core  (do core [%ask-card %q3 ~zod %s1 %c1 %ask profile 'Explain more' ~ 65.536 32.768])
  =^  cards  core  (on-arvo:core (request-wire core %question %q1 1) (finished 200 ~ (codex-answer 'Explanation' 10 5)))
  =/  questions  questions:(peek-ai core)
  =/  original  (~(got by questions) %q1)
  =/  reused  (~(got by questions) %q2)
  =/  job  (need (peek-work core %question %root %q2))
  ;:  weld
    (expect-eq !>(~) !>((requests queued)))
    (expect-eq !>([%queued 0]) !>([execution.pending attempt.pending]))
    (expect-eq !>([%answered 'Explanation' citations.original]) !>([status response citations]:reused))
    (expect-eq !>([%succeeded 0 ~]) !>([execution attempt deadline]:job))
    (expect-eq !>(1) !>(reuse-count.learning:(saved core)))
    (expect-eq !>(~[(request-wire core %question %q3 1)]) !>((turn (requests cards) |=([w=path *] ^-(path w)))))
  ==
::
::  Exact retained asks avoid a second invocation; changed inputs cannot reuse.
::
++  test-source-qualified-answer-reuse
  ^-  tang
  =/  started  connected-question
  =/  core  core.started
  =^  ignored  core  (on-arvo:core (request-wire core %question %q1 1) (finished 200 ~ (codex-answer 'Qualified explanation' 10 5)))
  =/  completed  (need (peek-work core %question %root %q1))
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =^  reused-cards  core  (run core [%ask-card %q2 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  reused  (~(got by questions:(peek-ai core)) %q2)
  =/  reused-work  (need (peek-work core %question %root %q2))
  =.  core  (do core [%edit-item ~zod %s1 %c1 'Card' *perm-config 'changed front' 'back'])
  =/  lookup
    |=  front=@t
    =/  query  [[%stack ~zod %s1 `%c1] 'Explain' %codex 5 32.768 ['Card' front 'back'] ~]
    =/  value  (peek-noun core /x/learning/[(scot %uv (jam query))])
    (json-rows (need ((soft json) value)) 'artifacts')
  =^  fresh-cards  core  (run core [%ask-card %q3 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  fresh  (~(got by questions:(peek-ai core)) %q3)
  ;:  weld
    (expect-eq !>(%succeeded) !>(execution.completed))
    (expect-eq !>(1) !>(attempt.completed))
    (expect-eq !>(%answered) !>(status.reused))
    (expect-eq !>('Qualified explanation') !>(response.reused))
    (expect-eq !>([0 0 0]) !>([attempt invocations consumed-output-bytes]:reused-work))
    (expect-eq !>(~) !>((requests reused-cards)))
    (expect-eq !>(1) !>((lent (lookup 'front'))))
    (expect-eq !>(~) !>((lookup 'changed front')))
    (expect-eq !>(~) !>((lookup 'Qualified explanation')))
    (expect-eq !>(%working) !>(status.fresh))
    (expect-eq !>(1) !>(attempt.fresh))
    (expect-eq !>(%.y) !>(?=(^ (request-on fresh-cards (request-wire core %question %q3 1)))))
  ==
::
++  test-archived-question-packet
  ^-  tang
  =/  core  core:connected-question
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%add-context-source %note [%stack ~zod %s1 ~] %note 'Note' '' 'Evidence'])
  =.  core  (do core [%set-context-egress %note (silt ~[%codex])])
  =.  core  (do core [%ask-card %q2 ~zod %s1 %c1 %ask profile 'Explain note' ~[[%note 0 ~ %.y %.y]] 65.536 32.768])
  =.  core  (do core [%remove-context-source %note])
  =^  moves  core  (on-arvo:core (request-wire core %question %q1 1) (finished 503 ~ 'down'))
  =/  wire  (request-wire core %question %q2 1)
  =/  answer  (finished 200 ~ (codex-answer 'From the note' 1 1))
  =/  revoked  (do core [%set-context-egress %note ~])
  =.  revoked  +:(on-arvo:revoked wire answer)
  =.  core  +:(on-arvo:core wire answer)
  =/  question  (~(got by questions:(peek-ai core)) %q2)
  =/  denied  (~(got by questions:(peek-ai revoked)) %q2)
  =/  query  [[%stack ~zod %s1 `%c1] 'Explain note' %codex 5 32.768 ['Card' 'front' 'back'] ~]
  =/  value  (peek-noun core /x/learning/[(scot %uv (jam query))])
  =/  rows  (json-rows (need ((soft json) value)) 'artifacts')
  =/  eligibility
    %+  turn  rows
    |=(row=json [(json-field row 'unavailable_reason') (json-field row 'eligible')])
  ;:  weld
    (expect-eq !>(%.y) !>(?=(^ (request-on moves wire))))
    (expect-eq !>([%answered 'From the note']) !>([status response]:question))
    (expect-eq !>(~[[s+'archived' b+%.n]]) !>(eligibility))
    (expect-eq !>([%failed 'egress-denied']) !>([status response]:denied))
    (expect-eq !>(~) !>(artifacts.learning:(peek-ai revoked)))
  ==
::
++  test-purge-preserves-change-outcomes
  ^-  tang
  =/  core  (connect (do ag [%new-stack %s1 'Stack' ~]) %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%request-change %plan %library profile 'Rename the stack' %.n])
  =.  core  (do core [%add-context-source %note [%change %plan] %note 'Note' '' 'New name'])
  =.  core  (do core [%set-context-egress %note (silt ~[%codex])])
  =/  note  (~(got by contexts:(peek-ai core)) %note)
  =/  purge=action  [%purge-evidence (silt ~[(need snapshot.note)])]
  =.  core  (do core [%start-change %plan])
  =/  wire  (request-wire core %change %plan 1)
  =/  failed  +:(on-arvo:core wire (finished 503 ~ 'down'))
  =/  normal  (run failed [%retry-change %plan])
  =/  op  (pairs:enjs:format ~[['kind' s+'rename-stack'] ['stack_id' s+'s1'] ['title' s+'New name'] ['original_title' s+'Stack']])
  =/  ready  (deliver-plan core 'Rename' ~[op])
  =/  plan  (~(got by changes:(peek-ai ready)) %plan)
  =/  applied  (do ready [%apply-change %plan (need plan.plan)])
  =/  rejected  (do ready [%reject-change %plan])
  =/  check
    |=  [c=agent:gall expected=change-status]
    ^-  tang
    =^  moves  c  (run c purge)
    =/  row  (~(got by changes:(peek-ai c)) %plan)
    =/  job  (need (peek-work c %change %root %plan))
    =/  cmd  (command-for c [%retry-change %plan])
    =^  retry  c  (on-poke:c %seer-action !>(cmd))
    =/  receipt  (peek-receipt c cmd)
    ;:  weld
      (expect-eq !>([expected 'evidence-purged' '' '' ~ '']) !>([status response prompt summary operations artifact]:row))
      (expect-eq !>(row) !>((~(got by changes:(peek-ai c)) %plan)))
      (expect-eq !>('blocked') !>((json-text receipt 'status')))
      (expect-eq !>('evidence-purged') !>((json-text receipt 'reason')))
      (expect-eq !>(~) !>((cancels moves)))
      (expect-eq !>(~) !>((requests retry)))
      (expect-eq !>(%.n) !>(retryable.job))
      ?.  =(%applied expected)  ~
      (expect-eq !>([%succeeded %committed]) !>([execution effect]:job))
    ==
  ;:  weld
    (expect-eq !>('New name') !>((stack-title (need (peek-stack applied %s1)))))
    (expect-eq !>(%.y) !>(?=(^ (request-on -.normal (request-wire core %change %plan 2)))))
    (check applied %applied)
    (check ready %ready)
    (check rejected %rejected)
    (check failed %failed)
  ==
::
++  test-purge-preserves-question-outcomes
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c1 'Card' *perm-config 'front' 'back'])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%add-context-source %note [%stack ~zod %s1 ~] %note 'Note' '' 'Evidence'])
  =.  core  (do core [%set-context-egress %note (silt ~[%codex])])
  =/  note  (~(got by contexts:(peek-ai core)) %note)
  =.  core  (do core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~[[%note 0 ~ %.y %.y]] 65.536 32.768])
  =/  wire  (request-wire core %question %q1 1)
  =/  answered  +:(on-arvo:core wire (finished 200 ~ (codex-answer 'Answer' 1 1)))
  =/  failed  +:(on-arvo:core wire (finished 503 ~ 'down'))
  =/  check
    |=  [c=agent:gall expected=question-status]
    ^-  tang
    =^  moves  c  (run c [%purge-evidence (silt ~[(need snapshot.note)])])
    =/  row  (~(got by questions:(peek-ai c)) %q1)
    =/  job  (need (peek-work c %question %root %q1))
    =/  cmd  (command-for c [%retry-card-question %q1])
    =^  retry  c  (on-poke:c %seer-action !>(cmd))
    =/  receipt  (peek-receipt c cmd)
    ;:  weld
      (expect-eq !>([expected 'evidence-purged' '' '' '' '']) !>([status response prompt title front back]:row))
      (expect-eq !>(row) !>((~(got by questions:(peek-ai c)) %q1)))
      (expect-eq !>('blocked') !>((json-text receipt 'status')))
      (expect-eq !>('evidence-purged') !>((json-text receipt 'reason')))
      (expect-eq !>(~) !>((cancels moves)))
      (expect-eq !>(~) !>((requests retry)))
      (expect-eq !>(%.n) !>(retryable.job))
      (expect-eq !>(?:(=(%answered expected) %succeeded %failed)) !>(execution.job))
    ==
  (weld (check answered %answered) (check failed %failed))
::
::  The label is part of the prompt. After a catalog refresh a new ask
::  may need a new call, but the same returned text must still be reusable.
::
++  test-answer-reuse-after-catalog-relabel
  ^-  tang
  =/  result  (finished 200 ~ (codex-answer 'Café' 0 0))
  =/  core  +:(on-arvo:core:connected-question (request-wire core:connected-question %question %q1 1) result)
  =.  core  (at-time core in-one-hour)
  =^  refresh  core  (run core [%refresh-catalog %codex])
  =.  core  +:(on-arvo:core (need (wire-headed refresh %seer-catalog)) (finished 200 ~ (catalog-body 'test' 'Renamed')))
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =/  ask=action  [%ask-card %q2 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768]
  =^  sent  core  (run core ask)
  =.  core  +:(on-arvo:core (request-wire core %question %q2 1) result)
  =/  published  (need (peek-work core %question %root %q2))
  =^  repeated  core  (run core [%ask-card %q3 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  answer  (~(got by questions:(peek-ai core)) %q3)
  =.  core  (do core [%delete-card-question %q2])
  =^  recreated  core  (run core ask)
  =/  work  (need (peek-work core %question %root %q2))
  ;:  weld
    (expect-eq !>('Renamed') !>(label.profile))
    (expect-eq !>(1) !>((lent (requests sent))))
    (expect-eq !>([1 5 `0]) !>([invocations consumed-output-bytes usage]:published))
    (expect-eq !>([%answered 'Café']) !>([status.answer response.answer]))
    (expect-eq !>(~) !>((requests repeated)))
    (expect-eq !>(~) !>((requests recreated)))
    (expect-eq !>([%succeeded 0 0 ~]) !>([execution invocations consumed-output-bytes usage]:work))
  ==
::
++  check-retry-from-memory
  |=  [core=agent:gall expected=$?(%queued %running %blocked %succeeded %failed %cancelled)]
  ^-  tang
  =/  before  (need (peek-work core %question %root %q1))
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%ask-card %q2 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =.  core  +:(on-arvo:core (request-wire core %question %q2 1) (finished 200 ~ (codex-answer 'Known' 2 1)))
  =^  retry  core  (run core [%retry-card-question %q1])
  =/  question  (~(got by questions:(peek-ai core)) %q1)
  =/  work  (need (peek-work core %question %root %q1))
  ;:  weld
    (expect-eq !>([expected 1 0]) !>([execution invocations consumed-output-bytes]:before))
    (expect-eq !>(~) !>((requests retry)))
    (expect-eq !>('Known') !>(response.question))
    (expect-eq !>(%.n) !>(=(packet.before packet.work)))
    (expect-eq !>([packet.question ~ ~]) !>([packet stop-reason deadline]:work))
    (expect-eq !>([%succeeded 0 0 ~]) !>([execution invocations consumed-output-bytes usage]:work))
  ==
::
++  test-retry-reuses-answer-without-charging-the-previous-call
  ^-  tang
  =/  core  core:connected-question
  =.  core  +:(on-arvo:core (request-wire core %question %q1 1) (finished 503 ~ 'down'))
  (check-retry-from-memory core %failed)
::
++  test-stopped-question-retries-from-memory
  ^-  tang
  =/  core  core:connected-question
  ;:  weld
    (check-retry-from-memory (do core [%cancel-work [%question ~zod %root %q1]]) %cancelled)
    (check-retry-from-memory (do core [%retire-operation-epoch ~]) %blocked)
  ==
::
++  test-purge-cancels-dependent-requests
  ^-  tang
  =/  core  (deck-with-cards 'Stack' ~[%c1])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  +:(web-source core %page 'https://example.com/page')
  =.  core  +:(on-arvo:core (request-wire core %context %page 1) (finished 200 ~ 'Evidence'))
  =.  core  (do core [%set-context-egress %page (silt ~[%codex])])
  =/  page  (~(got by contexts:(peek-ai core)) %page)
  =.  core  (do core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~[[%page 0 ~ %.y %.y]] 65.536 32.768])
  =.  core  (do core [%refresh-context-source %page])
  =.  core  +:(web-source core %other 'https://example.com/other')
  =.  core  (do core [%add-context-source %file [%stack ~zod %s1 ~] %clay 'File' '/~nec/base/file/txt' ''])
  =.  core  (take-clay core %file 0 'File text')
  =.  core  (do core [%refresh-context-source %file])
  =/  file  (~(got by contexts:(peek-ai core)) %file)
  =/  purge=action  [%purge-evidence (silt ~[(need snapshot.page) (need snapshot.file)])]
  =^  moves  core  (run core purge)
  =/  job  (need (peek-work core %question %root %q1))
  =/  leave=card:agent:gall  [%pass /shared-fetch/file/(scot %ud generation.file) %agent [~nec %seer] %leave ~]
  =^  late  core  (on-arvo:core (request-wire core %question %q1 1) (finished 200 ~ (codex-answer 'Late' 1 1)))
  =^  repeated  core  (run (when core in-one-hour) purge)
  ;:  weld
    (expect-eq !>(2) !>((lent (cancels moves))))
    (expect-eq !>(%.y) !>((cancel-on moves (request-wire core %question %q1 1))))
    (expect-eq !>(%.y) !>((cancel-on moves (request-wire core %context %page 2))))
    (expect-eq !>(%.y) !>((lien moves |=(c=card:agent:gall =(c leave)))))
    (expect-eq !>(~) !>(outstanding-keens:(saved core)))
    (expect-eq !>([%failed %unknown]) !>([execution effect]:job))
    (expect-eq !>(%unknown) !>(effect:(need (peek-work core %question %root %q1))))
    (expect-eq !>(%working) !>(status:(~(got by contexts:(peek-ai core)) %other)))
    (expect-eq !>(~) !>((passes (weld late repeated))))
  ==
::
::  Attaching evidence never grants provider egress implicitly.
::
++  test-source-egress-requires-owner-grant
  ^-  tang
  =/  core  (deck-with-cards 'Stack' ~[%c1])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%add-context-source %source [%stack ~zod %s1 ~] %note 'Private note' '' 'Private evidence'])
  =/  selections=(list evidence-selection)  ~[[%source 0 ~ %.y %.y]]
  =^  denied-cards  core  (run core [%ask-card %denied ~zod %s1 %c1 %ask profile 'Explain' selections 65.536 32.768])
  =/  denied  (~(got by questions:(peek-ai core)) %denied)
  =/  denied-work  (need (peek-work core %question %root %denied))
  =.  core  (do core [%set-context-egress %source (silt ~[%codex])])
  =^  allowed-cards  core  (run core [%ask-card %allowed ~zod %s1 %c1 %ask profile 'Explain' selections 65.536 32.768])
  =/  allowed  (~(got by questions:(peek-ai core)) %allowed)
  ;:  weld
    (expect-eq !>(%failed) !>(status.denied))
    (expect-eq !>(0) !>(attempt.denied-work))
    (expect-eq !>(~) !>((requests denied-cards)))
    (expect-eq !>(%working) !>(status.allowed))
    (expect-eq !>(%.y) !>(?=(^ packet.allowed)))
    (expect-eq !>(%.y) !>(?=(^ (request-on allowed-cards (request-wire core %question %allowed 1)))))
  ==
::
++  test-bounded-library-omissions
  ^-  tang
  =/  core  (connect (do ag [%new-stack %s1 'Study' ~]) %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  ::  One omission row per remote stack exceeds the observation budget.
  =/  st  (saved core)
  =/  prefix  (rep 3 (reap 116 'x'))
  =.  stack-subs.st
    %-  malt
    %+  turn  (gulf 1 900)
    |=  n=@ud
    =/  id=@tas  (@tas (cat 3 prefix (scot %ud n)))
    [[~nec id] %*(. *stack name id)]
  =^  cards  core  (run (load-state st) [%request-change %plan %library profile 'Study' %.y])
  =/  change  (~(got by changes:(peek-ai core)) %plan)
  ?~  packet.change  [leaf+"missing plan packet: {(trip response.change)}" ~]
  =/  packet  (~(got by packets.evidence:(peek-ai core)) u.packet.change)
  =/  front  (need (de:json:html front.request.packet))
  =/  rows  (json-rows front 'omissions')
  =/  omitted
    %+  roll  rows
    |=  [row=json total=@ud]
    ?.  =('remote-read-only' (json-text row 'reason'))  total
    (add total (fall (get-number:net row 'count') 1))
  ;:  weld
    (expect-eq !>(%working) !>(status.change))
    (expect-eq !>(1) !>((lent (requests cards))))
    (expect-eq !>(1) !>((lent (json-rows front 'observations'))))
    (expect-eq !>(900) !>(omitted))
    (expect-eq !>(%.y) !>((lth (lent rows) 900)))
  ==
::
++  test-bounded-library-navigation
  ^-  tang
  =/  query  read-query
  =/  empty  (peek-read ag query)
  =/  core  (do ag [%new-stack %bounded 'Bounded stack' ~])
  =/  body  (rep 3 (reap 8.000 'x'))
  =.  core
    =/  remaining=@ud  100
    |-
    ?:  =(0 remaining)  core
    =/  id=@tas  (cat 3 'card-' (scot %ud remaining))
    =.  core
      (do core [%new-item ~zod ~zod %bounded id 'Card' *perm-config body body])
    $(remaining (dec remaining))
  =/  orientation  (peek-read core query)
  =.  query  query(kind %card, stack `%bounded, limit 7)
  =/  walk
    =/  cursor=(unit @t)  ~
    =/  seen=(list @t)  ~
    =/  proof=tang  ~
    =/  pages=@ud  0
    |-
    ?>  (lth pages 20)
    =/  page  (peek-read core query(cursor cursor))
    =.  proof
      ;:  weld  proof
        (expect-eq !>('ok') !>((json-text page 'status')))
        (expect-eq !>(%.y) !>((lte (met 3 (en:json:html page)) max-bytes.query)))
      ==
    =/  rows  (json-rows page 'cards')
    =.  seen  (weld seen (turn rows |=(row=json (json-text row 'card_id'))))
    =/  next  (json-field page 'next_cursor')
    ?~  next  [seen proof]
    ?>  ?=(%s -.next)
    $(cursor `p.next, pages +(pages))
  =/  all-ids  -.walk
  =/  detail
    (peek-read core query(id `%card-42, projection %detail, limit 1))
  =/  selected  (snag 0 (json-rows detail 'cards'))
  =/  restored  +:(on-load:ag on-save:core)
  =/  reloaded  (peek-read restored query(id `%card-42, projection %detail, limit 1))
  =/  card-count  (json-field (json-field (json-field orientation 'counts') 'card') 'total')
  ;:  weld  +.walk
    (expect-eq !>('ok') !>((json-text empty 'status')))
    (expect-eq !>(n+'100') !>(card-count))
    (expect-eq !>(100) !>((lent all-ids)))
    (expect-eq !>(100) !>((lent ~(tap in (sy all-ids)))))
    (expect-eq !>(%.y) !>((lte (met 3 (en:json:html orientation)) 32.768)))
    (expect-eq !>(body) !>((json-text selected 'front')))
    (expect-eq !>(body) !>((json-text selected 'back')))
    (expect-eq !>((json-rows detail 'cards')) !>((json-rows reloaded 'cards')))
  ==
::
++  test-page-keeps-prefix-before-oversized-row
  ^-  tang
  =/  title  (rep 3 (reap 1.024 'a'))
  =/  core  (do ag [%new-stack %s1 title ~])
  =.  core  (do core [%new-stack %s2 title ~])
  =/  query  %*(. read-query kind %stack, projection %detail, limit 1)
  =/  first  (snag 0 (json-rows (peek-read core query) 'stacks'))
  =/  second  ?:(=('s1' (json-text first 'stack_id')) %s2 %s1)
  =.  core  (do core [%edit-stack second (rep 3 (reap 8.192 'b'))])
  ::  Room for the first row and cursor, not the omission as well.
  =/  one  (peek-read core query)
  =.  query  query(limit 2, max-bytes (add 32 (met 3 (en:json:html one))))
  =/  page  (peek-read core query)
  ?.  =('ok' (json-text page 'status'))
    (expect-eq !>('ok') !>((json-text page 'status')))
  =/  next  (peek-read core query(cursor `(json-text page 'next_cursor')))
  =/  gap  (snag 0 (json-rows next 'omissions'))
  ;:  weld
    (expect-eq !>((json-rows one 'stacks')) !>((json-rows page 'stacks')))
    (expect-eq !>(%.y) !>((lte (met 3 (en:json:html page)) max-bytes.query)))
    (expect-eq !>('row-too-large') !>((json-text gap 'reason')))
    (expect-eq !>(b+%.y) !>((json-field next 'complete')))
  ==
::
++  test-learning-packed-query
  ^-  tang
  =/  pack
    |=  size=@ud
    =/  front  (crip (reap size 'x'))
    (jam [[%stack ~zod %s1 `%c1] 'Explain' %codex 5 32.768 ['Card' front 'back'] ~])
  =/  lookup
    |=  raw=@ta
    (need ((soft json) (peek-noun ag /x/learning/[raw])))
  =/  small  (scot %uv (pack 2.050))
  =/  large  (scot %uv (pack 2.200))
  =/  extra  (scot %uv (cat 0 (pack 1) 1))
  ;:  weld
    (expect-eq !>(%.y) !>((lte (met 3 small) 4.096)))
    (expect-eq !>(%.y) !>((gth (met 3 large) 4.096)))
    (expect-eq !>(~) !>((json-rows (lookup small) 'artifacts')))
    (expect-eq !>('invalid-query') !>((json-text (lookup large) 'code')))
    (expect-eq !>('invalid-query') !>((json-text (lookup extra) 'code')))
  ==
::
++  test-read-trailing-bits
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'One' ~])
  =.  core  (do core [%new-stack %s2 'Two' ~])
  =/  query  %*(. read-query kind %stack, limit 1)
  =/  first  (peek-read core query)
  =/  cursor  (json-text first 'next_cursor')
  =/  second  (peek-read core query(cursor `cursor))
  =/  extra  (scot %uv (cat 0 (slav %uv cursor) 1))
  =/  bad-cursor  (peek-read core query(cursor `extra))
  =/  raw  (scot %uv (cat 0 (jam query) 1))
  =/  bad-query  (need ((soft json) (peek-noun core /x/agent-read/[raw])))
  ;:  weld
    (expect-eq !>('ok') !>((json-text second 'status')))
    (expect-eq !>(1) !>((lent (json-rows second 'stacks'))))
    (expect-eq !>('invalid-query') !>((json-text bad-cursor 'status')))
    (expect-eq !>('invalid-query') !>((json-text bad-query 'status')))
  ==
::
++  test-scoped-cursor-and-watermark
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'One' ~])
  =.  core  (do core [%new-stack %s2 'Two' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %a 'A' *perm-config 'front-a' 'back-a'])
  =.  core  (do core [%new-item ~zod ~zod %s1 %b 'B' *perm-config 'front-b' 'back-b'])
  =/  query  read-query
  =.  query  query(kind %card, stack `%s1, limit 1)
  =/  first  (peek-read core query)
  =/  cursor  (json-text first 'next_cursor')
  =/  token  (json-text first 'watermark')
  =.  core  (do core [%new-item ~zod ~zod %s2 %c 'C' *perm-config 'unrelated' 'body'])
  =/  unchanged  (peek-read core query(since `token))
  =/  second  (peek-read core query(cursor `cursor))
  =/  first-id  (json-text (snag 0 (json-rows first 'cards')) 'card_id')
  =/  second-id  (json-text (snag 0 (json-rows second 'cards')) 'card_id')
  =/  wrong-scope  (peek-read core query(stack `%s2, cursor `cursor))
  =.  core  (do core [%edit-item ~zod %s1 %a 'Changed' *perm-config 'front-a' 'back-a'])
  =/  expired  (peek-read core query(cursor `cursor))
  =/  refreshed  (peek-read core query)
  =/  bad-cursor  (peek-read core query(cursor `'not-a-cursor'))
  ;:  weld
    (expect-eq !>('unchanged') !>((json-text unchanged 'status')))
    (expect-eq !>(a+~) !>((json-field unchanged 'cards')))
    (expect-eq !>('ok') !>((json-text second 'status')))
    (expect-eq !>(%.y) !>(!=(first-id second-id)))
    (expect-eq !>(b+%.y) !>((json-field second 'complete')))
    (expect-eq !>('snapshot-expired') !>((json-text wrong-scope 'status')))
    (expect-eq !>('snapshot-expired') !>((json-text expired 'status')))
    (expect-eq !>(b+%.n) !>((json-field expired 'complete')))
    (expect-eq !>('ok') !>((json-text refreshed 'status')))
    (expect-eq !>('invalid-query') !>((json-text bad-cursor 'status')))
  ==
::
::  The alignment canary tests serve this same fixture against the
::  external contract. Compare names as a list so duplicates cannot hide.
::
++  test-published-tool-catalog
  ^-  tang
  =/  res  (on-peek:ag /x/mcp/tools)
  ?>  ?=([~ ~ %noun *] res)
  =/  tools  !<((list tool:mcp) q.u.u.res)
  =/  expected  (need (de:json:html (of-wain:format tool-catalog)))
  ?>  ?=(%o -.expected)
  =/  names  (turn tools |=(d=tool:mcp name.d))
  =/  mismatches
    %+  murn  tools
    |=  d=tool:mcp
    ^-  (unit @t)
    =/  params
      %-  pairs:enjs:format
      %+  turn  ~(tap by parameters.d)
      |=  [key=@t spec=def:parameter:tool:mcp]
      [key s+type.spec]
    =/  required  (turn (sort required.d aor) |=(key=@t s+key))
    =/  schema  (pairs:enjs:format ~[['parameters' params] ['required' a+required]])
    ?:  =(`schema (~(get by p.expected) name.d))  ~
    `name.d
  ;:  weld
    (expect-eq !>((sort ~(tap in ~(key by p.expected)) aor)) !>((sort names aor)))
    (expect-eq !>(~) !>(mismatches))
  ==
::
++  test-detail-budget-excludes-card-headers
  ^-  tang
  =/  title  (rep 3 (reap 4.096 'a'))
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c1 title *perm-config 'front' 'back'])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  query  %*(. read-query projection %detail, limit 1, max-bytes 8.192)
  =/  check
    |=  [page=json collection=@t]
    ^-  tang
    =/  cards
      %+  turn  (json-rows page collection)
      |=  row=json
      [(json-text row 'title') (json-text row 'front') (json-text row 'back')]
    ;:  weld
      (expect-eq !>(~[[title 'front' 'back']]) !>(cards))
      (expect-eq !>(~) !>((json-rows page 'omissions')))
      (expect-eq !>(%.y) !>((lte (met 3 (en:json:html page)) max-bytes.query)))
    ==
  =/  question  query(kind %question, id `%q1)
  =/  limited  (peek-read core question(max-bytes 5.000))
  ;:  weld
    (check (peek-read core query(kind %card, stack `%s1, id `%c1)) 'cards')
    (check (peek-read core question) 'questions')
    (expect-eq !>(~) !>((json-rows limited 'questions')))
    (expect-eq !>('row-too-large') !>((json-text (snag 0 (json-rows limited 'omissions')) 'reason')))
    (expect-eq !>(%.y) !>((lte (met 3 (en:json:html limited)) 5.000)))
  ==
::
++  test-bounded-detail-and-work-resumption
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'One' ~])
  =/  quotes  (rep 3 (reap 2.048 '"'))
  =.  core  (do core [%new-item ~zod ~zod %s1 %a 'A' *perm-config quotes quotes])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%ask-card %q1 ~zod %s1 %a %ask profile 'Explain' ~ 65.536 32.768])
  =.  core  (do core [%request-login %login-claude %claude])
  =/  query  read-query
  =/  metadata  (peek-read core query(kind %question, status `%working))
  =/  question  (snag 0 (json-rows metadata 'questions'))
  ?>  ?=(%o -.question)
  =/  detail  (peek-read core query(kind %question, id `%q1, projection %detail, limit 1, max-bytes 65.536))
  =/  answerable  (snag 0 (json-rows detail 'questions'))
  =/  logins  (peek-read core query(kind %login, projection %detail))
  =/  login  (snag 0 (json-rows logins 'logins'))
  ?>  ?=(%o -.login)
  =/  limited  (peek-read core query(kind %card, stack `%s1, id `%a, projection %detail, max-bytes 5.000))
  =/  tiny  (peek-read core query(max-bytes 1.024))
  =/  missing  (peek-read core query(kind %question, id `%not-found))
  ;:  weld
    (expect-eq !>(%.n) !>((~(has by p.question) 'front')))
    (expect-eq !>(%.n) !>((~(has by p.question) 'question')))
    (expect-eq !>(quotes) !>((json-text answerable 'front')))
    (expect-eq !>('Explain') !>((json-text answerable 'question')))
    (expect-eq !>(%.n) !>((~(has by p.login) 'verifier')))
    (expect-eq !>(%.n) !>((~(has by p.login) 'nonce')))
    (expect-eq !>(%.n) !>((~(has by p.login) 'auth_url')))
    (expect-eq !>('ok') !>((json-text limited 'status')))
    (expect-eq !>(~) !>((json-rows limited 'cards')))
    (expect-eq !>('row-too-large') !>((json-text (snag 0 (json-rows limited 'omissions')) 'reason')))
    (expect-eq !>(b+%.y) !>((json-field limited 'complete')))
    (expect-eq !>('not-found') !>((json-text missing 'status')))
    (expect-eq !>(%.y) !>((lte (met 3 (en:json:html limited)) 5.000)))
    (expect-eq !>(%.y) !>((lte (met 3 (en:json:html tiny)) 1.024)))
  ==
::
++  test-foreign-card-actions-leave-local-card-alone
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Local' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c1 'Local' *perm-config 'front' 'back'])
  =.  core  (do core [%answered-item ~zod %s1 %c1 %good])
  =/  edit  (command-for core [%edit-item ~nec %s1 %c1 'Other' *perm-config 'new' 'back'])
  =/  raise  (command-for core [%raise-item ~nec %s1 %c1])
  =/  edited  (do-command core edit)
  =/  raised  (do-command core raise)
  ;:  weld
    (expect-eq !>('wrong-owner') !>((json-text (peek-receipt edited edit) 'reason')))
    (expect-eq !>('wrong-owner') !>((json-text (peek-receipt raised raise) 'reason')))
    (expect-eq !>('front') !>((front-of (need (peek-stack edited %s1)) %c1)))
    (expect-eq !>(~) !>((peek-queue raised)))
  ==
::
++  test-owner-command-and-remote-review-copy
  ^-  tang
  =/  core  (do ag [%new-stack %shared 'Local stack' ~])
  =.  core
    (do core [%new-item ~zod ~zod %shared %local 'Local card' *perm-config 'front' 'back'])
  =/  peer  ~(. seer-agent %*(. bol our ~nec, src ~nec))
  =.  peer  (do peer [%new-stack %shared 'Remote stack' ~])
  =.  peer
    (do peer [%new-item ~nec ~nec %shared %remote 'Remote card' *perm-config 'remote-front' 'remote-back'])
  =/  source  (need (peek-stack peer %shared))
  =/  incoming  (agent-via core %*(. bol src ~nec))
  =/  denied
    (mule |.((do incoming [%begin-capture %foreign 'No' 'No' 'No' 'No'])))
  =.  incoming
    +:(on-agent:incoming /import/~nec/shared [%fact %seer-stack !>(source)])
  =.  core  +:(on-load:ag on-save:incoming)
  =/  st  (saved core)
  =.  receipt-count.operating.st  4.095
  =.  core  (load-state st)
  =/  cmd  (command-for core [%answered-item ~nec %shared %remote %good])
  =^  cards  core  (on-poke:core %seer-action !>(cmd))
  =/  receipt  (peek-receipt core cmd)
  =/  local  (need (peek-stack core %shared))
  =/  row  (~(got by items.local) %remote)
  ?>  ?=(%.y -.info.local)
  ;:  weld
    (expect-eq !>(%.y) !>(?=(%| -.denied)))
    (expect-eq !>('Local stack') !>(title.p.info.local))
    (expect-eq !>(%.y) !>((~(has by items.local) %local)))
    (expect-eq !>(~zod) !>(author.content.row))
    (expect-eq !>('remote-front') !>((front-of local %remote)))
    (expect-eq !>(row) !>((~(got by review-items.local) %remote)))
    (expect-eq !>(0) !>((copies cards)))
    (expect-eq !>(4.096) !>(receipt-count.operating:(saved core)))
    (expect-eq !>('ok') !>((json-text receipt 'status')))
    (expect-eq !>('committed') !>((json-text receipt 'effect')))
    (expect-eq !>(n+'2') !>((json-field receipt 'after_count')))
    (expect-eq !>(%.y) !>(present:(need (peek-version core %card ~zod %shared %remote))))
    (expect-eq !>(+(next-review-id.st)) !>(next-review-id:(saved core)))
  ==
::
::  The provider sees c1 through c8. Card c2 has left the queue.
::
++  pending-card-plan
  ^-  agent:gall
  =/  core  (deck-with-cards 'Stack' ~[%c1 %c2 %c3 %c4 %c5 %c6 %c7 %c8 %c9])
  =.  core  (do core [%answered-item ~zod %s1 %c2 %good])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  (do core [%request-change %plan %library profile 'Delete one card and queue another' %.y])
::
++  finish-card-plan
  |=  [core=agent:gall deleted=@tas]
  ^-  agent:gall
  =/  operation
    |=  [kind=@t id=@tas]
    %-  pairs:enjs:format
    :~  ['kind' s+kind]
        ['stack_id' s+'s1']
        ['card_id' s+id]
        ['original_title' s+'Card']
        ['original_front' s+'front']
        ['original_back' s+'back']
    ==
  =/  ops  ~[(operation 'delete-card' deleted) (operation 'queue-card' %c2)]
  (deliver-plan core 'Update cards' ops)
::
++  deliver-plan
  |=  [core=agent:gall summary=@t ops=(list json)]
  ^-  agent:gall
  =/  text  (en:json:html (pairs:enjs:format ~[['summary' s+summary] ['operations' a+ops] ['citations' a+~]]))
  =/  body  (codex-stream text 10 5)
  +:(on-arvo:core (request-wire core %change %plan 1) (finished 200 ~ body))
::
++  test-provider-card-plan-approval
  ^-  tang
  =/  core  (finish-card-plan pending-card-plan %c1)
  =/  request  (~(got by changes:(peek-ai core)) %plan)
  =/  before  (need (peek-stack core %s1))
  =/  apply=action  [%apply-change %plan (fall plan.request 0x0)]
  =/  approved  (do core apply)
  =/  after  (need (peek-stack approved %s1))
  ::  A grade after preview invalidates the whole plan.
  =/  graded  (do core [%answered-item ~zod %s1 %c1 %good])
  =/  cmd  (command-for graded apply)
  =/  refused  (do-command graded cmd)
  ;:  weld
    (expect-eq !>(%ready) !>(status.request))
    %+  expect-eq  !>([1 46])
    !>([invocations consumed-output-bytes]:(need (peek-work core %change %root %plan)))
    (expect-eq !>(%.y) !>((~(has by items.before) %c1)))
    (expect-eq !>(%.n) !>((~(has by review-items.before) %c2)))
    (expect-eq !>(%applied) !>(status:(~(got by changes:(peek-ai approved)) %plan)))
    (expect-eq !>(%.n) !>((~(has by items.after) %c1)))
    (expect-eq !>(%.n) !>((~(has by review-items.after) %c1)))
    (expect-eq !>(%.y) !>((~(has by review-items.after) %c2)))
    (expect-eq !>('stale-precondition') !>((json-text (peek-receipt refused cmd) 'reason')))
    (expect-eq !>((peek-stack graded %s1)) !>((peek-stack refused %s1)))
  ==
::
++  test-provider-plan-compares-blank-originals
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %a 'A' *perm-config 'front' ''])
  =.  core  (do core [%new-item ~zod ~zod %s1 %b 'B' *perm-config '' 'back'])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c 'C' *perm-config ' ' ''])
  =.  core  (do core [%answered-item ~zod %s1 %c %good])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%request-change %plan %library profile 'Update cards' %.y])
  =/  finish
    |=  extra=@t
    ^-  agent:gall
    =/  text
      %+  rap  3
      :~  '{"summary":"Update","operations":['
          '{"kind":"edit-card","stack_id":"s1","card_id":"a","title":"A","front":"front","back":"filled","original_title":"A","original_front":"front"'
          extra
          '},{"kind":"delete-card","stack_id":"s1","card_id":"b","original_title":"B","original_front":"","original_back":"back"},'
          '{"kind":"queue-card","stack_id":"s1","card_id":"c","original_title":"C","original_front":" ","original_back":""}],"citations":[]}'
      ==
    =/  body  (codex-stream text 10 5)
    +:(on-arvo:core (request-wire core %change %plan 1) (finished 200 ~ body))
  =/  rejected
    |=  extra=@t
    ^-  tang
    (expect-eq !>(%failed) !>(status:(~(got by changes:(peek-ai (finish extra))) %plan)))
  =/  staged  (finish ',"original_back":""')
  =/  request  (~(got by changes:(peek-ai staged)) %plan)
  =/  done  (do staged [%apply-change %plan (fall plan.request 0x0)])
  =/  after  (need (peek-stack done %s1))
  ;:  weld
    (expect-eq !>(%ready) !>(status.request))
    (expect-eq !>(['A' 'front' 'filled']) !>((item-text:effects (~(got by items.after) %a))))
    (expect-eq !>(%.n) !>((~(has by items.after) %b)))
    (expect-eq !>(%.y) !>((~(has by review-items.after) %c)))
    (rejected '')
    (rejected ',"original_back":null')
    (rejected ',"original_back":" "')
  ==
::
++  test-provider-card-plan-refuses-stale-and-omitted
  ^-  tang
  =/  core  pending-card-plan
  ::  Restore the original text so only the frozen revision detects the edit.
  =/  edited  (do core [%edit-item ~zod %s1 %c1 'Changed' *perm-config 'front' 'back'])
  =.  edited  (do edited [%edit-item ~zod %s1 %c1 'Card' *perm-config 'front' 'back'])
  =/  stale  (finish-card-plan edited %c1)
  =/  omitted  (finish-card-plan core %c9)
  ;:  weld
    (expect-eq !>(%failed) !>(status:(~(got by changes:(peek-ai stale)) %plan)))
    (expect-eq !>((peek-stack edited %s1)) !>((peek-stack stale %s1)))
    (expect-eq !>(%failed) !>(status:(~(got by changes:(peek-ai omitted)) %plan)))
    (expect-eq !>((peek-stack core %s1)) !>((peek-stack omitted %s1)))
  ==
::
++  test-change-freeze-failure-attempt
  ^-  tang
  =/  core  (connect navigation %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%request-change %plan %library profile 'Rename' %.n])
  =.  core  (do core [%add-context-source %note [%change %plan] %note 'Note' '' 'Private'])
  =^  moves  core  (run core [%start-change %plan])
  =/  request  (~(got by changes:(peek-ai core)) %plan)
  =/  job  (need (peek-work core %change %root %plan))
  =/  receipts
    %+  skim  ~(val by receipts.operating:(saved core))
    |=  r=operation-receipt
    ?&(=(%dispatch-work action.r) =(`[%change ~zod %root %plan] work.r))
  =/  receipt  (snag 0 receipts)
  ;:  weld
    (expect-eq !>(~) !>((requests moves)))
    (expect-eq !>([%failed %failed %blocked %egress-denied]) !>([status.request execution.job status.receipt reason.receipt]))
    (expect-eq !>([1 1 `1 0]) !>([attempt.request attempt.job attempt.receipt invocations.job]))
  ==
::
++  test-busy-provider-clears-retry-metadata
  ^-  tang
  =/  core  pending-card-plan
  =.  core  +:(on-arvo:core (request-wire core %change %plan 1) cancelled)
  =/  failed  (need (peek-work core %change %root %plan))
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%request-change %other %library profile 'Other' %.y])
  =/  retry  (command-for core [%retry-change %plan])
  =.  core  (do-command core retry)
  =/  job  (need (peek-work core %change %root %plan))
  =/  request  (~(got by changes:(peek-ai core)) %plan)
  =/  receipt  (~(got by receipts.operating:(saved core)) [epoch.retry operation.retry])
  ;:  weld
    (expect-eq !>(%.y) !>(?&(?=(^ deadline.failed) ?=(^ stop-reason.failed) ?=(^ packet.failed))))
    (expect-eq !>([%queued ~ ~ ~ ~ 0]) !>([execution deadline stop-reason packet packet-digest invocations]:job))
    (expect-eq !>([1 1 `1]) !>([attempt.request attempt.job attempt.receipt]))
  ==
::
++  test-retry-change-dispatches-once
  ^-  tang
  =/  core  +:(on-arvo:pending-card-plan (request-wire pending-card-plan %change %plan 1) (finished 503 ~ 'down'))
  =/  failed  (~(got by changes:(peek-ai core)) %plan)
  =/  queued  (do (do core [%clear-account %codex]) [%retry-change %plan])
  =/  waiting  (need (peek-work queued %change %root %plan))
  =^  retry  core  (run core [%retry-change %plan])
  =/  second  (~(got by changes:(peek-ai core)) %plan)
  =^  again  core  (run core [%retry-change %plan])
  ::  A valid plan from the failed attempt cannot settle its replacement.
  =.  core  (finish-card-plan core %c1)
  =/  current  (~(got by changes:(peek-ai core)) %plan)
  =/  job  (need (peek-work core %change %root %plan))
  =/  wire  (request-wire core %change %plan 2)
  =.  core  +:(on-arvo:core wire (finished 429 ~ 'slow down'))
  =/  limited  (~(got by changes:(peek-ai core)) %plan)
  ;:  weld
    (expect-eq !>([%failed 'provider-unavailable']) !>([status.failed response.failed]))
    (expect-eq !>([%queued 1 ~ ~ ~ `%sign-in-required]) !>([execution attempt deadline packet packet-digest stop-reason]:waiting))
    (expect-eq !>([%working 2 '']) !>([status.second attempt.second response.second]))
    (expect-eq !>(~[wire]) !>((turn (requests retry) |=([w=path *] w))))
    (expect-eq !>(~) !>((requests again)))
    (expect-eq !>([%working 2]) !>([status.current attempt.current]))
    (expect-eq !>([1 0 ~]) !>([invocations consumed-output-bytes usage]:job))
    (expect-eq !>([%failed 'provider-rate-limited']) !>([status.limited response.limited]))
  ==
::
++  test-unsent-change-can-be-discarded
  ^-  tang
  =/  core  (connect ag %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%request-change %unsent %library profile 'Add a card' %.n])
  =/  discarded  (do core [%reject-change %unsent])
  =/  after-start  (do discarded [%start-change %unsent])
  ;:  weld
    (expect-eq !>(%draft) !>(status:(~(got by changes:(peek-ai core)) %unsent)))
    (expect-eq !>(%rejected) !>(status:(~(got by changes:(peek-ai discarded)) %unsent)))
    (expect-eq !>(%rejected) !>(status:(~(got by changes:(peek-ai after-start)) %unsent)))
  ==
::
++  test-imported-plan-references
  ^-  tang
  =/  deck  (string-to-symbol "1Deck")
  =/  id  (string-to-symbol "2Card")
  =/  core  (do ag [%new-stack deck 'Deck' ~])
  =.  core  (do core [%new-item ~zod ~zod deck id 'Card' *perm-config 'front' 'back'])
  =.  core  (do core [%answered-item ~zod deck id %good])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%request-change %plan %library profile 'Queue the card' %.y])
  =/  op
    %-  pairs:enjs:format
    :~  ['kind' s+'queue-card']  ['stack_id' s+deck]  ['card_id' s+id]
        ['original_title' s+'Card']  ['original_front' s+'front']  ['original_back' s+'back']
    ==
  =.  core  (deliver-plan core 'Queue' ~[op])
  =/  plan  (~(got by changes:(peek-ai core)) %plan)
  =.  core  (do core [%apply-change %plan (fall plan.plan 0x0)])
  ::  A reference is not permission to create another non-symbol.
  =/  create=state-operation  [%create-card deck (string-to-symbol "3New") 'New' 'front' 'back' '' '' '']
  =/  fences  (capture-preconditions:effects ~zod versions.operating:(saved core) ~[create])
  =/  cmd  (command-for core [%propose-change %new 'Create' 'New card' ~[create] fences])
  =/  rejected  (do-command core cmd)
  ;:  weld
    (expect-eq !>(%ready) !>(status.plan))
    (expect-eq !>(`(list review)`~[[~zod deck id]]) !>((peek-queue core)))
    (expect-eq !>('operation-shape') !>((json-text (peek-receipt rejected cmd) 'reason')))
  ==
::
++  test-derive-card-id-from-numbered-title
  ^-  tang
  =/  core  (connect (do ag [%new-stack %s1 'Stack' ~]) %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%request-change %plan %library profile 'Add two cards' %.y])
  =/  create
    |=  title=@t
    %-  pairs:enjs:format
    :~  ['kind' s+'create-card']  ['stack_id' s+'s1']  ['title' s+title]
        ['front' s+'front']  ['back' s+'back']
    ==
  =/  ops  ~[(create '2026 Review') (create 'Next Year')]
  =.  core  (deliver-plan core 'Cards' ops)
  =/  plan  (~(got by changes:(peek-ai core)) %plan)
  =.  core  (do core [%apply-change %plan (fall plan.plan 0x0)])
  =/  items  items:(need (peek-stack core %s1))
  ;:  weld
    (expect-eq !>(%ready) !>(status.plan))
    (expect-eq !>(%.y) !>((~(has by items) %card-2026-review)))
    (expect-eq !>(%.y) !>((~(has by items) %next-year)))
  ==
::
++  test-activity-keeps-important-outcomes-visible
  ^-  tang
  =/  receipt
    %*  .  *operation-receipt
      authority  %operator
      status     %ok
      effect     %none
    ==
  =/  rows=(list operation-receipt)
    :~  receipt(id 'answer', action %answered-item)
        receipt(id 'queue', action %update-review)
        receipt(id 'create', action %new-stack)
        receipt(id 'cleanup', action %collect-retained)
        receipt(id 'system-cleanup', action %collect-retained, authority %system)
        receipt(id 'blocked-review', action %answered-item, status %blocked)
        receipt(id 'unknown-work', action %dispatch-work, authority %system, effect %unknown)
        receipt(id 'dispatch', action %dispatch-work, authority %system)
        receipt(id 'failed-dispatch', action %dispatch-work, authority %system, status %blocked)
        receipt(id 'catalog', action %replace-assistant-models, authority %system)
        receipt(id 'rotate', action %rotate-account, authority %system)
    ==
  =/  visible
    %+  turn  (skip rows operation-background)
    |=(record=operation-receipt id.record)
  (expect-eq !>(~['create' 'cleanup' 'blocked-review' 'unknown-work' 'failed-dispatch']) !>(visible))
::
++  test-delete-capture-archives-only-its-sources
  ^-  tang
  =/  core  (do ag [%begin-capture %cap 'Capture' 'Goal' '' 'Owner'])
  =.  core  (do core [%begin-capture %other 'Other' 'Goal' '' 'Owner'])
  =.  core  (do core [%add-context-source %note [%capture %cap] %note 'Note' '' 'Evidence'])
  =.  core  (do core [%add-context-source %keep [%capture %other] %note 'Other' '' 'Separate'])
  =/  early  (peek-ai (do core [%delete-capture %cap]))
  =.  core  (do core [%discard-capture %cap])
  =/  before  (~(got by contexts:(peek-ai core)) %note)
  =/  after  (peek-ai (do core [%delete-capture %cap]))
  =/  archived  (~(got by contexts.after) %note)
  ;:  weld
    (expect-eq !>(%open) !>(status:(~(got by captures.early) %cap)))
    (expect-eq !>(%.y) !>(active:(~(got by contexts.early) %note)))
    (expect-eq !>(%.y) !>(active.before))
    (expect-eq !>(%.n) !>((~(has by captures.after) %cap)))
    (expect-eq !>(%.n) !>(active.archived))
    (expect-eq !>(`(need snapshot.before)) !>(snapshot.archived))
    (expect-eq !>(%.y) !>(active:(~(got by contexts.after) %keep)))
  ==
::
++  test-complete-capture-actions
  ^-  tang
  =/  core  (do ag [%begin-capture %cap 'Capture' 'Goal' 'Source' 'Owner'])
  =/  closed  (do core [%discard-capture %cap])
  =/  actions
    |=  agent=agent:gall
    =/  query  read-query
    =/  page  (peek-read agent query(kind %capture, id `%cap))
    (json-rows (snag 0 (json-rows page 'captures')) 'legal_next_actions')
  =/  offers
    |=  [rows=(list json) name=@t]
    (lien rows |=(row=json =(row [%s name])))
  =/  after  (actions closed)
  ;:  weld
    (expect-eq !>(%.y) !>((offers (actions core) 'seer/prepare-capture')))
    (expect-eq !>(%.n) !>((offers after 'seer/prepare-capture')))
    (expect-eq !>(%.n) !>((offers after 'seer/stage-card')))
    (expect-eq !>(%.y) !>((offers after 'seer/lookup-learning')))
  ==
::
++  test-action-path-octets
  ^-  tang
  =/  core  ag
  =/  body  (crip "name=deck&title=Deck&idempotency-epoch={(trip (peek-epoch core))}&operation-id=create")
  =/  sent  (exchange core owner %'POST' '/apps/seer/actions/new-stack%00' ~ `(as-octs:mimes:html body))
  ;:  weld
    (expect-eq !>(400) !>((status res.sent)))
    (expect-eq !>(%.n) !>(?=(^ (peek-stack core.sent %deck))))
  ==
::
++  test-repeated-http-fields
  ^-  tang
  =/  core  ag
  =/  epoch  (peek-epoch core)
  =/  fields  (crip "idempotency-epoch={(trip epoch)}&operation-id=first&name=deck&title=Original")
  =/  reject
    |=  extra=@t
    ^-  tang
    =/  body  (as-octs:mimes:html (cat 3 fields extra))
    =/  sent  (exchange core owner %'POST' '/apps/seer/actions/new-stack' ~ `body)
    ;:  weld
      (expect-eq !>(400) !>((status res.sent)))
      (expect-eq !>(stacks:(saved core)) !>(stacks:(saved core.sent)))
      (expect-eq !>(receipts.operating:(saved core)) !>(receipts.operating:(saved core.sent)))
    ==
  ;:  weld
    (reject '&operation-id=last')
    (reject ';operation%2Did=first')
    (reject (cat 3 '&idempotency-epoch=' epoch))
    (reject '&na%6de=other')
    (reject '&title=Replacement')
  ==
::
++  test-form-field-octets
  ^-  tang
  =/  core  ag
  =/  prefix  (crip "idempotency-epoch={(trip (peek-epoch core))}&operation-id=create&")
  =/  created
    |=  fields=@t
    =/  body  (as-octs:mimes:html (cat 3 prefix fields))
    =/  sent  (exchange core owner %'POST' '/apps/seer/actions/new-stack' ~ `body)
    (bind (peek-stack core.sent %deck) stack-title)
  ;:  weld
    (expect-eq !>(`'Deck%00') !>((created 'name=deck&title=Deck%2500')))
    (expect-eq !>(~) !>((created 'name%00=deck&title=Deck')))
    (expect-eq !>(~) !>((created 'name=deck%00&title=Deck')))
    (expect-eq !>(~) !>((created 'name=deck%00;title=Deck')))
    (expect-eq !>(~) !>((created 'name=deck&title=Deck%00')))
    (expect-eq !>(~) !>((created 'name=deck&title=De%00ck')))
  ==
::
++  test-form-octets
  ^-  tang
  =/  core  ag
  =/  body  (crip "name=deck&title=Deck&idempotency-epoch={(trip (peek-epoch core))}&operation-id=create")
  =/  size  (met 3 body)
  =/  created
    |=  length=@ud
    =/  sent  (exchange core owner %'POST' '/apps/seer/actions/new-stack' ~ `[length body])
    ?=(^ (peek-stack core.sent %deck))
  ;:  weld
    (expect-eq !>(%.y) !>((created size)))
    (expect-eq !>(%.n) !>((created +(size))))
    (expect-eq !>(%.n) !>((created (dec size))))
  ==
::
::  a page answers htmx with only the title in its head, and is otherwise
::  the page any other request gets. both vary on the header htmx sends,
::  so a cache never hands a tab the one without scripts and styles. both
::  open with the doctype, so a browser lays the page out in standards mode
::
++  test-htmx-page-head
  ^-  tang
  =/  core  rwkv-deck
  =/  deck
    %-  crip
    "idempotency-epoch={(trip (peek-epoch core))}&operation-id=create&name=deck&title=Deck"
  =/  page
    |=  [method=method:http url=@t body=(unit octs) headers=header-list:http]
    ^-  [vary=(unit @t) head=tape rest=tape]
    =/  sent  (exchange core owner method url headers body)
    =/  html  (trip q:(need data.res.sent))
    =/  size  (add (lent "</head>") (need (find "</head>" html)))
    :+  (get-header:http 'vary' headers.response-header.res.sent)
      (scag size html)
    (slag size html)
  =/  requests=(list [method=method:http url=@t body=(unit octs)])
    :~  [%'GET' '/apps/seer/review' ~]
        [%'GET' '/apps/seer/inbox' ~]
        [%'GET' '/apps/seer/stacks' ~]
        [%'POST' '/apps/seer/actions/new-stack' `(as-octs:mimes:html deck)]
    ==
  %-  zing
  %+  turn  requests
  |=  [method=method:http url=@t body=(unit octs)]
  ^-  tang
  =/  full  (page method url body ~)
  =/  swap  (page method url body ~[['hx-request' 'true']])
  =/  start  "<!doctype html><html lang=\"en\"><head>"
  ;:  weld
    (expect-eq !>([%.y %.y]) !>([?=(^ (find "<style" head.full)) ?=(^ (find "<script" head.full))]))
    (expect-eq !>(start) !>((scag (lent start) head.full)))
    (expect-eq !>((weld start "<title>Seer</title></head>")) !>(head.swap))
    (expect-eq !>(rest.full) !>(rest.swap))
    (expect-eq !>([`'HX-Request' `'HX-Request']) !>([vary.full vary.swap]))
  ==
::
++  version-query
  |=  [core=agent:gall key=entity-key]
  ^-  @t
  =/  ver  (need (peek-version core key))
  (crip "&incarnation={(scow %ud incarnation.ver)}&content-revision={(scow %ud content-revision.ver)}")
::
++  post-form
  |=  [core=agent:gall route=@t fields=@t]
  ^-  [receipt=operation-receipt res=simple-payload:http cards=(list card:agent:gall) core=agent:gall]
  =/  epoch  (peek-epoch core)
  =/  url  (cat 3 '/apps/seer/actions/' route)
  =/  body  (rap 3 fields '&idempotency-epoch=' epoch '&operation-id=submit' ~)
  =/  sent  (exchange core owner %'POST' url ~ `[(met 3 body) body])
  =/  receipt  (~(got by receipts.operating:(saved core.sent)) [(slav %da epoch) 'submit'])
  [receipt sent]
::
++  work-query
  |=  [page=simple-payload:http n=@ud]
  ^-  @t
  =/  inc  (snag n (form-values page "work-incarnation"))
  =/  attempt  (snag n (form-values page "work-attempt"))
  =/  execution  (snag n (form-values page "work-execution"))
  (crip "&work-incarnation={(trip inc)}&work-attempt={(trip attempt)}&work-execution={(trip execution)}")
::
++  test-question-work-forms
  ^-  tang
  =/  core  core:connected-question
  =/  key  'return=review&work-kind=question&work-owner=~zod&work-scope=root&work-id=q1'
  =/  cancel  (cat 3 key (work-query -:(show core) 0))
  =/  question  'return=review&owner=~zod&stack=s1&question-id=q1'
  =/  failed  +:(on-arvo:core (request-wire core %question %q1 1) (finished 429 ~ 'slow down'))
  =/  page  -:(show failed)
  =/  retry  (cat 3 question (work-query page 0))
  =/  dismiss  (cat 3 question (work-query page 1))
  =/  running  (do failed [%retry-card-question %q1])
  =/  again  +:(on-arvo:running (request-wire running %question %q1 2) (finished 503 ~ 'down'))
  =/  stopped  (post-form running 'cancel-work' cancel)
  =/  retried  (post-form again 'retry-card-question' retry)
  =/  deleted  (post-form again 'delete-card-question' dismiss)
  =/  current  (post-form failed 'delete-card-question' dismiss)
  =/  stale
    |=  r=operation-receipt
    (expect-eq !>([%conflict %stale-form]) !>([status.r reason.r]))
  ;:  weld
    (stale receipt:(post-form core 'cancel-work' key))
    (stale receipt:(post-form failed 'cancel-work' cancel))
    (stale receipt.stopped)
    (expect-eq !>(~) !>((cancels cards.stopped)))
    (expect-eq !>((peek-work running %question %root %q1)) !>((peek-work core.stopped %question %root %q1)))
    (stale receipt.retried)
    (expect-eq !>(~) !>((requests cards.retried)))
    (stale receipt.deleted)
    (expect-eq !>(questions:(peek-ai again)) !>(questions:(peek-ai core.deleted)))
    (expect-eq !>(%ok) !>(status.receipt.current))
    (expect-eq !>(~) !>(questions:(peek-ai core.current)))
  ==
::
::  the new question has the same id, execution state and attempt
::
++  test-cancel-refuses-recreated-question
  ^-  tang
  =/  core  core:connected-question
  =/  key  'return=review&work-kind=question&work-owner=~zod&work-scope=root&work-id=q1'
  =/  fields  (cat 3 key (work-query -:(show core) 0))
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%delete-card-question %q1])
  =.  core  (do core [%ask-card %q1 ~zod %s1 %c1 %ask profile 'Another' ~ 65.536 32.768])
  =/  job  (need (peek-work core %question %root %q1))
  =/  old  (post-form core 'cancel-work' fields)
  =/  fresh  (post-form core 'cancel-work' (cat 3 key (work-query -:(show core) 0)))
  ;:  weld
    (expect-eq !>([%running 1]) !>([execution.job attempt.job]))
    (expect-eq !>([%conflict %stale-form]) !>([status.receipt.old reason.receipt.old]))
    (expect-eq !>(~) !>((cancels cards.old)))
    (expect-eq !>(%ok) !>(status.receipt.fresh))
    (expect-eq !>(~[(request-wire core %question %q1 1)]) !>((cancels cards.fresh)))
  ==
::
++  test-change-retry-form
  ^-  tang
  =/  failed  +:(on-arvo:pending-card-plan (request-wire pending-card-plan %change %plan 1) (finished 503 ~ 'down'))
  =/  page  -:(send failed owner %'GET' '/apps/seer/inbox' ~ ~)
  =/  fields  (cat 3 'change-id=plan' (work-query page 0))
  =/  fresh  (post-form failed 'retry-change' fields)
  =/  running  (do failed [%retry-change %plan])
  =/  again  +:(on-arvo:running (request-wire running %change %plan 2) (finished 503 ~ 'down'))
  =/  old  (post-form again 'retry-change' fields)
  ;:  weld
    (expect-eq !>(%ok) !>(status.receipt.fresh))
    (expect-eq !>(%.y) !>(?=(^ (request-on cards.fresh (request-wire core.fresh %change %plan 2)))))
    (expect-eq !>([%conflict %stale-form]) !>([status.receipt.old reason.receipt.old]))
    (expect-eq !>(~) !>((requests cards.old)))
    (expect-eq !>(changes:(peek-ai again)) !>(changes:(peek-ai core.old)))
  ==
::
++  test-delete-forms-refuse-replacements
  ^-  tang
  =/  core  navigation
  =/  page  -:(send core owner %'GET' '/apps/seer/stack/~zod/s1' ~ ~)
  =/  shown
    |=  n=@ud
    =/  inc  (snag n (form-values page "incarnation"))
    =/  rev  (snag n (form-values page "content-revision"))
    (crip "&incarnation={(trip inc)}&content-revision={(trip rev)}")
  =/  card-fields  'stack=s1&item=c1'
  =/  deleted  (do core [%delete-item %s1 %c1])
  =/  replaced  (do deleted [%new-item ~zod ~zod %s1 %c1 'Other' *perm-config 'new' 'answer'])
  =/  absent  (post-form deleted 'delete-item' (cat 3 card-fields (shown 1)))
  =/  old-card  (post-form replaced 'delete-item' (cat 3 card-fields (shown 1)))
  =/  current  (version-query replaced %card ~zod %s1 %c1)
  =/  new-card  (post-form replaced 'delete-item' (cat 3 card-fields current))
  =/  missing  (post-form replaced 'delete-item' card-fields)
  =/  invalid  (post-form replaced 'delete-item' (cat 3 card-fields '&incarnation=x&content-revision=1'))
  =/  gone  (do core [%delete-stack ~zod %s1])
  =/  next  (do gone [%new-stack %s1 'Another' ~])
  =/  old-stack  (post-form next 'delete-stack' (cat 3 'stack=s1' (shown 0)))
  =/  new-stack  (post-form next 'delete-stack' (cat 3 'stack=s1' (version-query next %stack ~zod %root %s1)))
  ;:  weld
    (expect-eq !>((version-query core %card ~zod %s1 %c1)) !>((shown 1)))
    (expect-eq !>((version-query core %stack ~zod %root %s1)) !>((shown 0)))
    (expect-eq !>([%conflict %stale-form]) !>([status.receipt.old-card reason.receipt.old-card]))
    (expect-eq !>((peek-stack replaced %s1)) !>((peek-stack core.old-card %s1)))
    (expect-eq !>(%stale-form) !>(reason.receipt.absent))
    (expect-eq !>(%stale-form) !>(reason.receipt.missing))
    (expect-eq !>(%stale-form) !>(reason.receipt.invalid))
    (expect-eq !>(%ok) !>(status.receipt.new-card))
    (expect-eq !>(~) !>(items:(need (peek-stack core.new-card %s1))))
    (expect-eq !>([%conflict %stale-form]) !>([status.receipt.old-stack reason.receipt.old-stack]))
    (expect-eq !>((peek-stack next %s1)) !>((peek-stack core.old-stack %s1)))
    (expect-eq !>(%ok) !>(status.receipt.new-stack))
    (expect-eq !>(~) !>((peek-stack core.new-stack %s1)))
  ==
::
++  test-assistant-form-refuses-replacement
  ^-  tang
  =/  core  (connect navigation %codex)
  =/  page  -:(show core)
  =/  inc  (snag 0 (form-values page "incarnation"))
  =/  rev  (snag 0 (form-values page "content-revision"))
  =/  old  (crip "&incarnation={(trip inc)}&content-revision={(trip rev)}")
  =/  changed  (do core [%edit-item ~zod %s1 %c1 'Changed' *perm-config 'new' 'text'])
  =/  gone  (do core [%delete-item %s1 %c1])
  =/  next  (do gone [%new-item ~zod ~zod %s1 %c1 'Another' *perm-config 'front' 'back'])
  =/  submit
    |=  [c=agent:gall mode=@t fence=@t]
    =/  fields  'return=review&owner=~zod&stack=s1&item=c1&question=Explain&model=codex-test&max-bytes=65536&excerpt-bytes=32768&mode='
    (post-form c 'ask-card' (rap 3 fields mode fence ~))
  =/  edited  (submit changed 'edit' old)
  =/  stale  (submit next 'edit' old)
  =/  ask  (submit next 'ask' old)
  =/  fresh  (submit next 'edit' (version-query next %card ~zod %s1 %c1))
  ;:  weld
    (expect-eq !>((version-query core %card ~zod %s1 %c1)) !>(old))
    (expect-eq !>(%stale-form) !>(reason.receipt.edited))
    (expect-eq !>([%conflict %stale-form]) !>([status.receipt.stale reason.receipt.stale]))
    (expect-eq !>(%stale-form) !>(reason.receipt.ask))
    (expect-eq !>(~) !>((requests cards.stale)))
    (expect-eq !>(~) !>(questions:(peek-ai core.stale)))
    (expect-eq !>(evidence:(saved next)) !>(evidence:(saved core.stale)))
    (expect-eq !>((peek-stack next %s1)) !>((peek-stack core.stale %s1)))
    (expect-eq !>(%ok) !>(status.receipt.fresh))
    (expect-eq !>(1) !>((lent (requests cards.fresh))))
  ==
::
++  test-retry-rechecks-only-edit-subjects
  ^-  tang
  =/  core  (connect navigation %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =/  retry
    |=  mode=assistant-mode
    =/  sent  (do core [%ask-card %q1 ~zod %s1 %c1 mode profile 'Explain' ~ 65.536 32.768])
    =/  failed  +:(on-arvo:sent (request-wire sent %question %q1 1) (finished 429 ~ 'slow down'))
    =/  changed  (do failed [%edit-item ~zod %s1 %c1 'Changed' *perm-config 'new' 'text'])
    =/  fields  (cat 3 'return=review&owner=~zod&stack=s1&question-id=q1' (work-query -:(show failed) 0))
    (post-form changed 'retry-card-question' fields)
  =/  edit  (retry %edit)
  =/  ask  (retry %ask)
  =/  question  (~(got by questions:(peek-ai core.ask)) %q1)
  =/  packet  (~(got by packets.evidence:(peek-ai core.ask)) (need packet.question))
  ;:  weld
    (expect-eq !>([%conflict %content-conflict]) !>([status.receipt.edit reason.receipt.edit]))
    (expect-eq !>(~) !>((requests cards.edit)))
    (expect-eq !>(%ok) !>(status.receipt.ask))
    (expect-eq !>(1) !>((lent (requests cards.ask))))
    (expect-eq !>(['Changed' 'new' 'text']) !>([title front back]:request.packet))
  ==
::
++  test-sharing-form-keeps-revocation
  ^-  tang
  =/  core  (do navigation [%add-context-source %note [%stack ~zod %s1 ~] %note 'Note' '' 'Text'])
  =.  core  (do core [%set-context-egress %note (silt ~[%codex])])
  =/  page  -:(send core owner %'GET' '/apps/seer/stack/~zod/s1' ~ ~)
  =/  seen  (snag 0 (form-values page "policy-revision"))
  =/  revoked  (do core [%set-context-egress %note ~])
  =/  source  (~(got by contexts:(peek-ai revoked)) %note)
  =/  current  (scot %ud policy-revision.source)
  =/  fields  'return=inbox&context-id=note&codex=1&claude=1&policy-revision='
  =/  missing  (post-form revoked 'set-context-egress' 'context-id=note&codex=1')
  =/  malformed  (post-form revoked 'set-context-egress' (cat 3 fields 'bad'))
  =/  stale  (post-form revoked 'set-context-egress' (cat 3 fields seen))
  =/  replay  (post-form core.stale 'set-context-egress' (cat 3 fields current))
  =/  both  (post-form revoked 'set-context-egress' (cat 3 fields current))
  =/  fresh  (post-form revoked 'set-context-egress' (cat 3 'return=inbox&context-id=note&claude=1&policy-revision=' current))
  =/  updated  (~(got by contexts:(peek-ai core.fresh)) %note)
  ;:  weld
    (expect-eq !>([%conflict %stale-form]) !>([status.receipt.stale reason.receipt.stale]))
    (expect-eq !>(%stale-form) !>(reason.receipt.missing))
    (expect-eq !>(%stale-form) !>(reason.receipt.malformed))
    (expect-eq !>(~) !>(egress:(~(got by contexts:(peek-ai core.stale)) %note)))
    (expect-eq !>(source) !>((~(got by contexts:(peek-ai core.replay)) %note)))
    (expect-eq !>(%.y) !>(?=(^ (find "different submitted content" (trip q:(need data.res.replay))))))
    (expect-eq !>(%ok) !>(status.receipt.fresh))
    (expect-eq !>((silt ~[%claude])) !>(egress.updated))
    (expect-eq !>((silt `(list ai-provider)`~[%codex %claude])) !>(egress:(~(got by contexts:(peek-ai core.both)) %note)))
    (expect-eq !>(+(policy-revision.source)) !>(policy-revision.updated))
  ==
::
++  test-numbered-work-forms
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =/  web  (@tas '1web')
  =/  cap  (@tas '2cap')
  =/  plan  (@tas '3plan')
  =^  ignored  core  (web-source core web 'https://example.com/a')
  =.  core  (do core [%begin-capture cap 'Capture' 'Goal' '' 'Owner'])
  =/  op=state-operation  [%create-stack %other '' 'Another' '' '' '' '' '']
  =/  fences=(list entity-precondition)  ~[[[%stack ~zod %root %other] ~ %.y %.n]]
  =.  core  (do core [%propose-change plan 'Create' 'Stack' ~[op] fences])
  =/  post
    |=  [act=action fields=@t]
    =/  receipt  receipt:(post-form core -.act (cat 3 fields '&return=inbox'))
    ?.  =(-.act action.receipt)  'wrong-action'
    (scot %tas status.receipt)
  =/  discard  (cat 3 'capture=2cap&proposals-digest=' (scot %ux (shax (jam ~))))
  =/  page  -:(send core owner %'GET' '/apps/seer/stack/~zod/s1' ~ ~)
  =/  cancel  (cat 3 'work-kind=context&work-owner=~zod&work-scope=root&work-id=1web' (work-query page 0))
  ;:  weld
    (expect-eq !>('ok') !>((post [%rename-context-source web 'New'] 'context-id=1web&label=New')))
    (expect-eq !>('ok') !>((post [%cancel-work [%context ~zod %root web]] cancel)))
    (expect-eq !>('ok') !>((post [%discard-capture cap] discard)))
    (expect-eq !>('ok') !>((post [%reject-change plan] 'change-id=3plan')))
  ==

++  test-long-default-source-label
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =/  prefix  (crip (reap 239 'a'))
  =/  locator  (cat 3 prefix 'é.txt')
  =/  attach
    |=  label=@t
    =/  body
      ;:  (cury cat 3)
        'owner=~zod&stack=s1&kind=file&content=Text&return=inbox&locator='
        prefix  '%C3%A9.txt&label='  label
        '&operation-id=attach&idempotency-epoch='  (peek-epoch core)
      ==
    =/  sent  (exchange core owner %'POST' '/apps/seer/actions/add-context-source' ~ `[(met 3 body) body])
    %+  turn  ~(val by contexts:(peek-ai core.sent))
    |=  source=context-source
    [status label locator]:source
  ;:  weld
    (expect-eq !>(~[[%ready prefix locator]]) !>((attach '')))
    (expect-eq !>(~[[%ready 'Named' locator]]) !>((attach 'Named')))
    (expect-eq !>(~) !>((attach (cat 3 prefix 'xx'))))
  ==
::
++  test-browser-source-preparation-accepts-decimal-budgets
  ^-  tang
  =/  core  (connect ag %codex)
  =.  core  (do core [%begin-capture %cap 'Capture' 'Goal' 'Source' 'Owner'])
  =.  core  (do core [%add-context-source %source [%capture %cap] %note 'Note' '' 'Source'])
  =.  core  (do core [%set-context-egress %source (silt ~[%codex])])
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =/  act=action  [%prepare-capture %cap profile ~[[%source 0 ~ %.y %.y]] 32.768 8.192]
  =/  cmd  (make-command (slav %da (peek-epoch core)) 'web-prepare' act)
  =/  body
    (crip "capture=cap&model=codex-test&context-source=1&max-bytes=32768&excerpt-bytes=8192&idempotency-epoch={(trip (peek-epoch core))}&operation-id=web-prepare")
  =/  sent  (exchange core owner %'POST' '/apps/seer/actions/prepare-capture' ~ `[(met 3 body) body])
  (expect-eq !>('ok') !>((json-text (peek-receipt core.sent cmd) 'status')))
::
++  test-model-slug-lookup
  ^-  tang
  =/  core  (connect ag %codex)
  =/  lookup
    |=  id=@tas
    ^-  (unit assistant-model)
    (need ((soft ,(unit assistant-model)) (peek-noun core /x/assistant-model/[id])))
  =/  found  (need (lookup %codex-test))
  ;:  weld
    (expect-eq !>(%codex-test) !>(id.found))
    (expect-eq !>(`~) !>((mole |.((lookup (@tas '1missing'))))))
  ==
::
++  test-model-resume-after-catalog-refresh
  ^-  tang
  =/  core  (connect ag %codex)
  =/  query  %*(. read-query kind %model)
  =/  models  (peek-read core query)
  =/  overview  (peek-context core)
  =.  core  (at-time core in-one-hour)
  =^  refresh  core  (run core [%refresh-catalog %codex])
  =.  core  +:(on-arvo:core (need (wire-headed refresh %seer-catalog)) (finished 200 ~ (catalog-body 'test' 'Test')))
  =/  resumed  (peek-read core query(since `(json-text models 'watermark')))
  =/  next  (peek-context core)
  =/  provider  (snag 0 (json-rows next 'providers'))
  ;:  weld
    (expect-eq !>('ok') !>((json-text resumed 'status')))
    (expect-eq !>((scot %da in-one-hour)) !>((json-text provider 'catalog_observed_at')))
    (expect-eq !>(%.n) !>(=((json-text overview 'watermark') (json-text next 'watermark'))))
  ==
::
++  test-stack-path-misses
  ^-  tang
  =/  fetch
    |=  url=@t
    -:(send ag owner %'GET' url ~ ~)
  =/  miss  [[404 ~] ~]
  ;:  weld
    (expect-eq !>(miss) !>((fetch '/apps/seer/stack/zod/s1')))
    (expect-eq !>(miss) !>((fetch '/apps/seer/stack/~zod/bad%2Fname')))
    (expect-eq !>(miss) !>((fetch '/apps/seer/stack/~zod/Bad?desk=base')))
    (expect-eq !>(miss) !>((fetch '/apps/seer/stack/~zod/s1/extra')))
  ==
::
++  test-aero-manifest-is-served-as-json
  ^-  tang
  =/  res  -:(send ag owner %'GET' '/apps/seer/aero.json' ~ ~)
  =/  expected=json
    (pairs:enjs:format ~[['module' s+'seer'] ['minVersion' s+'1.0.0']])
  ;:  weld
    (expect-eq !>(200) !>((status res)))
    (expect-eq !>(`'application/json') !>((get-header:http 'content-type' headers.response-header.res)))
    (expect-eq !>(`expected) !>((de:json:html q:(need data.res))))
  ==
::
++  notes-page
  |=  [contexts=(map @tas context-source) evidence=evidence-state page=page:index]
  ^-  tape
  =/  stack  (create-stack:effects [~zod 'Notes' %s1 %none fixed-now fixed-now] ~)
  %-  en-xml:html
  %:  render:index
    ~zod  fixed-now  ~  ~  (malt ~[[%s1 stack]])  ~  ~  ~  contexts  evidence  ~  ~  ~  ~  ~
    page  ~  ~  ~  ~  ~  ~  ~  *agent-state  *learning-state  ~  %.n
  ==
::
++  test-context-source-form-without-js
  ^-  tang
  =/  html  (notes-page ~ *evidence-state [%stack ~zod %s1])
  (expect-eq !>(%.y) !>(?=(^ (find "<option value=\"file\" disabled" html))))
::
++  test-failed-source-recovery
  ^-  tang
  =/  controls
    |=  [kind=context-kind locator=@t]
    =/  source=context-source
      %*  .  *context-source
        id       %source
        scope    [%stack ~zod %s1 ~]
        kind     kind
        locator  locator
        status   %failed
        active   %.y
      ==
    =/  contexts  (~(put by *(map @tas context-source)) %source source)
    =/  html  (notes-page contexts *evidence-state [%stack ~zod %s1])
    :-  ?=(^ (find "action=\"/apps/seer/actions/retry-context-source\"" html))
    ?=(^ (find "action=\"/apps/seer/actions/refresh-context-source\"" html))
  ;:  weld
    (expect-eq !>([%.n %.y]) !>((controls %clay '/~zod/base/file/txt')))
    (expect-eq !>([%.n %.y]) !>((controls %clay '/~nec/base/file/txt')))
    (expect-eq !>([%.y %.n]) !>((controls %web 'https://example.com')))
  ==
::
++  test-clay-member-attachment
  ^-  tang
  =/  offered
    |=  [coverage=evidence-coverage locator=@t expected=tape]
    =/  source=context-source
      %*  .  *context-source
        id       %notes
        scope    [%stack ~zod %s1 ~]
        kind     %clay
        label    'Notes'
        locator  locator
        status   %ready
        active   %.y
      ==
    =/  text  '=== listing notes\0a/notes/file/txt'
    =/  result  (publish-snapshot:ev ~zod fixed-now source text coverage locator ~ %clay-text *evidence-state)
    =/  contexts  (~(put by *(map @tas context-source)) %notes source.result)
    =/  html  (notes-page contexts store.result [%stack ~zod %s1])
    :-  ?=(^ (find "name=\"locator\" value=\"{expected}\"" html))
    ?=(^ (find ">1 file ·" html))
  ;:  weld
    (expect-eq !>([%.y %.y]) !>((offered %listing '/~zod/base/notes' "/~zod/base/notes/file/txt")))
    (expect-eq !>([%.y %.y]) !>((offered %listing '/notes' "/notes/file/txt")))
    (expect-eq !>([%.n %.n]) !>((offered %full '/~zod/base' "/~zod/base/notes/file/txt")))
  ==
::
++  test-clay-count-labels
  ^-  tang
  =/  render
    |=  [total=@ud hits=(list path)]
    (en-xml:html (clay-results:index ~zod "/apps/seer/stack/~zod/s1" %base total hits))
  =/  one  (render 1 ~[/one/txt])
  =/  filtered  (render 2 ~[/one/txt])
  =/  both  (render 2 ~[/one/txt /two/txt])
  ;:  weld
    (expect-eq !>(%.y) !>(?=(^ (find "showing 1 of 1 match · 1 file in base" one))))
    (expect-eq !>(%.y) !>(?=(^ (find "whole desk · 1 file as a listing" one))))
    (expect-eq !>(%.y) !>(?=(^ (find "1 of 1 match · 2 files" filtered))))
    (expect-eq !>(%.y) !>(?=(^ (find "2 of 2 matches · 2 files" both))))
    (expect-eq !>(%.y) !>(?=(^ (find "0 of 0 matches · 0 files" (render 0 ~)))))
  ==
::
::  the clay picker links each file back to the stack page that asked;
::  a return address that is not one of our stack pages links nowhere,
::  so a crafted clay-browse url cannot plant a javascript: link
::
++  test-clay-picker-links-only-to-stack-pages
  ^-  tang
  =/  render
    |=  ret=tape
    ^-  tape
    (en-xml:html (clay-results:index ~zod ret %seer 1 ~[/app/x/hoon]))
  =/  own  (render "/apps/seer/stack/~zod/s1")
  =/  hostile  (render "javascript:alert(1)//")
  =/  away  (render "https://evil.example/")
  ;:  weld
    %+  expect-eq  !>(%.y)
    !>(?=(^ (find "href=\"/apps/seer/stack/~zod/s1?pick=/~zod/seer/app/x/hoon\"" own)))
    (expect-eq !>(~) !>((find "javascript" hostile)))
    (expect-eq !>(~) !>((find "evil.example" away)))
    (expect-eq !>(%.y) !>(?=(^ (find "href=\"#\"" hostile))))
  ==
::
++  test-library-current-while-browsing-clay
  ^-  tang
  =/  current
    |=  page=page:index
    =/  html  (notes-page ~ *evidence-state page)
    ?=(^ (find "aria-current=\"page\" href=\"/apps/seer/stacks\"" html))
  ;:  weld
    (expect-eq !>(%.y) !>((current [%stack ~zod %s1])))
    (expect-eq !>(%.y) !>((current [%stack-browse ~zod %s1 'base' '' '' ''])))
    (expect-eq !>(%.n) !>((current [%subscriptions ~])))
  ==
::
++  prepared-capture
  |=  title=@t
  ^-  [core=agent:gall profile=assistant-model]
  =/  core  (do ag [%new-stack %s1 title ~])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%begin-capture %cap 'Capture' 'Goal' 'Source' 'Owner'])
  =.  core  (do core [%add-context-source %source [%capture %cap] %note 'Note' '' 'Source'])
  =.  core  (do core [%set-context-egress %source (silt ~[%codex])])
  =.  core  (do core [%prepare-capture %cap profile ~[[%source 0 ~ %.y %.y]] 65.536 32.768])
  [core profile]
::
++  staged-proposal  (stage-with-reason 'Reason')
::
++  stage-with-reason
  |=  reason=@t
  ^-  [core=agent:gall digest=@ux]
  =/  core  core:(prepared-capture 'One')
  =/  snapshot  (peek-ai core)
  =/  session  (~(got by captures.snapshot) %cap)
  =/  source  (~(got by contexts.snapshot) %source)
  =/  fences=(list entity-precondition)
    ~[[[%stack ~zod %root %s1] (peek-version core %stack ~zod %root %s1) %.n %.n] [[%card ~zod %s1 %c1] ~ %.y %.y]]
  =.  core
    (do core [%stage-card %cap %p1 %s1 %c1 'Card' 'front' 'back' reason 'Source' 'Owner' 'Goal' 'Claim' 'New' 'Caveat' packet.session ~[[(need snapshot.source) 0 6 'Source']] fences])
  =/  page  -:(send core owner %'GET' '/apps/seer/inbox' ~ ~)
  [core (slav %ux (snag 0 (form-values page "digest")))]
::
++  test-approval-requires-reviewed-evidence
  ^-  tang
  =/  old  staged-proposal
  =/  next  (stage-with-reason 'A different rationale')
  =/  approve
    |=  digest=@ux
    (post-form core.next 'approve-proposal' (cat 3 'capture=cap&proposal=p1&digest=' (scot %ux digest)))
  =/  stale  (approve digest.old)
  =/  fresh  (approve digest.next)
  =/  before  (peek-ai core.next)
  =/  after  (peek-ai core.stale)
  ;:  weld
    (expect-eq !>([%conflict %plan-digest-mismatch]) !>([status.receipt.stale reason.receipt.stale]))
    (expect-eq !>(captures.before) !>(captures.after))
    (expect-eq !>(artifacts.learning.before) !>(artifacts.learning.after))
    (expect-eq !>(~) !>(items:(need (peek-stack core.stale %s1))))
    (expect-eq !>(%ok) !>(status.receipt.fresh))
    (expect-eq !>(%.y) !>((~(has by items:(need (peek-stack core.fresh %s1))) %c1)))
    (expect-eq !>(1) !>(approved:(~(got by captures:(peek-ai core.fresh)) %cap)))
  ==
::
++  test-approval-refuses-new-live-duplicate
  ^-  tang
  =/  staged  staged-proposal
  =/  core  (do core.staged [%new-item ~zod ~zod %s1 %c2 'Card' *perm-config 'front' 'back'])
  =/  refused  (post-form core 'approve-proposal' (cat 3 'capture=cap&proposal=p1&digest=' (scot %ux digest.staged)))
  =/  before  (peek-ai core)
  =/  after  (peek-ai core.refused)
  ;:  weld
    (expect-eq !>([%blocked %duplicate-live-card]) !>([status reason]:receipt.refused))
    (expect-eq !>((peek-stack core %s1)) !>((peek-stack core.refused %s1)))
    (expect-eq !>(captures.before) !>(captures.after))
    (expect-eq !>(artifacts.learning.before) !>(artifacts.learning.after))
  ==
::
++  test-reject-refuses-reused-proposal-id
  ^-  tang
  =/  [core=agent:gall digest=@ux]  staged-proposal
  =/  page  -:(send core owner %'GET' '/apps/seer/inbox' ~ ~)
  =/  shown  (snag 0 (form-values page "proposal-artifact"))
  =/  session  (~(got by captures:(peek-ai core)) %cap)
  =/  first  (~(got by proposals.session) %p1)
  =/  stage
    |=  [agent=agent:gall id=@tas card=@tas front=@t]
    =/  fences=(list entity-precondition)
      ~[[[%stack ~zod %root %s1] (peek-version agent %stack ~zod %root %s1) %.n %.n] [[%card ~zod %s1 card] ~ %.y %.y]]
    (do agent [%stage-card %cap id %s1 card 'Another' front 'back' 'Reason' 'Source' 'Owner' 'Goal' 'Claim' 'New' 'Caveat' packet.session citations.first fences])
  =.  core  (stage core %p2 %c2 'Sibling')
  =.  core  (do core [%approve-proposal %cap %p1 digest])
  =.  core  (stage core %p1 %c3 'Replacement')
  =/  before  (peek-ai core)
  =/  current  (~(got by captures.before) %cap)
  =/  draft  (~(got by proposals.current) %p1)
  =/  fields  'capture=cap&proposal=p1&proposal-artifact='
  =/  stale  (post-form core 'reject-proposal' (cat 3 fields shown))
  =/  after  (peek-ai core.stale)
  =/  body  (crip "{(trip fields)}{(scow %ux (need artifact.draft))}&idempotency-epoch={(trip (peek-epoch core))}&operation-id=retry")
  =/  fresh  (exchange core.stale owner %'POST' '/apps/seer/actions/reject-proposal' ~ `(as-octs:mimes:html body))
  =/  left  (~(got by captures:(peek-ai core.fresh)) %cap)
  ;:  weld
    (expect-eq !>((scot %ux (need artifact.first))) !>(shown))
    (expect-eq !>(%c3) !>(card.draft))
    (expect-eq !>([%conflict %stale-form]) !>([status.receipt.stale reason.receipt.stale]))
    (expect-eq !>(captures.before) !>(captures.after))
    (expect-eq !>(artifacts.learning.before) !>(artifacts.learning.after))
    (expect-eq !>(1) !>(rejected.left))
    (expect-eq !>(~[%p2]) !>(~(tap in ~(key by proposals.left))))
  ==
::
++  test-discard-refuses-later-proposals
  ^-  tang
  =/  core  core:staged-proposal
  =/  session  (~(got by captures:(peek-ai core)) %cap)
  =/  first  (~(got by proposals.session) %p1)
  =/  fences=(list entity-precondition)
    ~[[[%stack ~zod %root %s1] (peek-version core %stack ~zod %root %s1) %.n %.n] [[%card ~zod %s1 %c2] ~ %.y %.y]]
  =/  next
    (do core [%stage-card %cap %p2 %s1 %c2 'Another' 'other' 'back' 'Reason' 'Source' 'Owner' 'Goal' 'Claim' 'New' 'Caveat' packet.session citations.first fences])
  =/  discard
    |=  shown=agent:gall
    =/  page  -:(send shown owner %'GET' '/apps/seer/inbox' ~ ~)
    =/  digest  (snag 0 (form-values page "proposals-digest"))
    (post-form next 'discard-capture' (cat 3 'capture=cap&proposals-digest=' digest))
  =/  stale  (discard core)
  =/  fresh  (discard next)
  =/  left  (~(got by captures:(peek-ai core.stale)) %cap)
  =/  closed  (~(got by captures:(peek-ai core.fresh)) %cap)
  ;:  weld
    (expect-eq !>([%conflict %stale-form]) !>([status.receipt.stale reason.receipt.stale]))
    (expect-eq !>(2) !>(~(wyt by proposals.left)))
    (expect-eq !>(0) !>(rejected.left))
    (expect-eq !>(%ok) !>(status.receipt.fresh))
    (expect-eq !>(~) !>(proposals.closed))
    (expect-eq !>(2) !>(rejected.closed))
  ==
::
++  test-proposal-warns-live-stack-watchers
  ^-  tang
  =/  core  core:staged-proposal
  =/  peer  (agent-via core %*(. bol src ~nec, sap ~))
  =/  watched  +:(on-watch:peer /stack/s1)
  ::  gall records the accepted watch in the next request's bowl
  ::
  =/  bowl  (eyre-bowl ~zod 'blob')
  =/  warns
    |=  feed=path
    ^-  ?
    =/  subs  ?~(feed sup.bowl (~(put by sup.bowl) ~[/remote] ~nec feed))
    =/  agent  (agent-via watched bowl(sup subs))
    =/  request=inbound-request:eyre
      %*(. *inbound-request:eyre authenticated %.y, request [%'GET' '/apps/seer/inbox' ~ ~])
    =/  page  res:(exchange-in 0 agent request)
    ?>  ?=(^ (form-values page "digest"))
    ?=(^ (find "Subscribers to the affected stacks will see these changes." (trip q:(need data.page))))
  ;:  weld
    (expect-eq !>(%.n) !>((warns ~)))
    (expect-eq !>(%.n) !>((warns /stack/other)))
    (expect-eq !>(%.y) !>((warns /stack/s1)))
  ==
::
++  test-inbox-confirms-only-applied-decisions
  ^-  tang
  =/  [core=agent:gall digest=@ux]  staged-proposal
  =/  decide
    |=  [route=@t hash=@ux]
    =/  url  (cat 3 '/apps/seer/actions/' route)
    =/  body  (crip "capture=cap&proposal=p1&digest={(scow %ux hash)}&idempotency-epoch={(trip (peek-epoch core))}&operation-id=decide")
    =/  page  -:(send core owner %'POST' url ~ `(as-octs:mimes:html body))
    =/  html  (trip q:(need data.page))
    :-  ?=(^ (find ">Added to library<" html))
    ?=(^ (find ">Rejected<" html))
  ;:  weld
    (expect-eq !>([%.y %.n]) !>((decide 'approve-proposal' digest)))
    (expect-eq !>([%.n %.y]) !>((decide 'reject-proposal' digest)))
    (expect-eq !>([%.n %.n]) !>((decide 'approve-proposal' 0x0)))
  ==
::
++  test-preview-proposal-scry
  ^-  tang
  =/  [core=agent:gall digest=@ux]  staged-proposal
  =/  lookup
    |=  [cap=@tas id=@tas]
    ^-  json
    =/  res  (on-peek:core /x/preview-proposal/[cap]/[id]/[(scot %ud 32.768)])
    ?>  ?=([~ ~ %json *] res)
    (need ((soft json) q.q.u.u.res))
  =/  preview  (lookup %cap %p1)
  =/  diff  (snag 0 (json-rows preview 'diffs'))
  ;:  weld
    (expect-eq !>('ok') !>((json-text preview 'status')))
    (expect-eq !>((scot %ux digest)) !>((json-text preview 'digest')))
    (expect-eq !>('create-card') !>((json-text diff 'operation')))
    (expect-eq !>('s1') !>((json-text diff 'stack_id')))
    (expect-eq !>('c1') !>((json-text diff 'card_id')))
    (expect-eq !>('front') !>((json-text (json-field diff 'after') 'front')))
    (expect-eq !>('not-found') !>((json-text (lookup %other %p1) 'reason')))
    (expect-eq !>('not-found') !>((json-text (lookup %cap %other) 'reason')))
  ==
::
++  test-read-observation-dependencies
  ^-  tang
  =/  [core=agent:gall digest=@ux]  staged-proposal
  =.  core  (do core [%approve-proposal %cap %p1 digest])
  =/  origin  (~(got by provenance:(peek-ai core)) [%s1 %c1])
  =/  query  read-query
  =/  overview  (peek-read core query)
  =/  cards  (peek-read core query(kind %card, stack `%s1))
  =/  row  (snag 0 (json-rows cards 'cards'))
  =.  query  query(owner `~nec)
  =/  before  (peek-read core query)
  =^  refresh  core  (run core [%refresh-catalog %codex])
  =^  ignored  core
    (on-arvo:core (need (wire-headed refresh %seer-catalog)) (finished 200 ~ (catalog-body 'test' 'Changed definition')))
  =/  after  (peek-read core query(since `(json-text before 'watermark')))
  ;:  weld
    (expect-eq !>(b+%.y) !>((json-field row 'has_provenance')))
    (expect-eq !>((peek-version core %card ~zod %s1 %c1)) !>(revision.origin))
    (expect-eq !>(n+'0') !>((json-field (json-field (json-field overview 'counts') 'card') 'without_provenance')))
    (expect-eq !>('Changed definition') !>(label:(~(got by models:(peek-ai core)) %codex-test)))
    (expect-eq !>('ok') !>((json-text after 'status')))
  ==
::
++  test-orientation-resume-after-sign-out
  ^-  tang
  =/  core  (connect ag %codex)
  =/  query  read-query
  =/  before  (peek-read core query)
  =.  core  (do core [%clear-account %codex])
  =/  after  (peek-read core query)
  =/  resumed  (peek-read core query(since `(json-text before 'watermark')))
  =/  current  (peek-read core query(since `(json-text after 'watermark')))
  ;:  weld
    (expect-eq !>(b+%.y) !>((json-field (snag 0 (json-rows before 'providers')) 'signed_in')))
    (expect-eq !>(b+%.n) !>((json-field (snag 0 (json-rows after 'providers')) 'signed_in')))
    (expect-eq !>('ok') !>((json-text resumed 'status')))
    (expect-eq !>((json-text after 'watermark')) !>((json-text resumed 'watermark')))
    (expect-eq !>('unchanged') !>((json-text current 'status')))
  ==
::
++  test-legacy-read-watermark
  ^-  tang
  =/  core  (do ag [%begin-capture %cap 'Capture' 'Goal' 'Source' 'Owner'])
  =/  query  %*(. read-query kind %capture)
  =/  page  (peek-read core query)
  ::  A stale cursor used to return this same tuple on failure.
  =/  epoch  epoch.operating:(saved core)
  =/  rev  (need (get-number:net page 'scope_revision'))
  =/  legacy  (scot %uv (jam [epoch rev (shax (jam query))]))
  =/  retry  (peek-read core query(since `legacy))
  =/  current  (peek-read core query(since `(json-text retry 'watermark')))
  ;:  weld
    (expect-eq !>('ok') !>((json-text retry 'status')))
    (expect-eq !>(1) !>((lent (json-rows retry 'captures'))))
    (expect-eq !>('unchanged') !>((json-text current 'status')))
  ==
::
++  test-failed-read-watermarks
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'One' ~])
  =.  core  (do core [%new-stack %s2 'Two' ~])
  =/  query  %*(. read-query kind %stack, limit 1)
  =/  first  (peek-read core query)
  =.  core  (do core [%new-stack %s3 'Three' ~])
  =/  expired  (peek-read core query(cursor `(json-text first 'next_cursor')))
  =/  retry  (peek-read core query(since `(json-text expired 'watermark')))
  =/  exact  query(id `%absent)
  =/  missing  (peek-read core exact)
  =/  again  (peek-read core exact(since `(json-text missing 'watermark')))
  ;:  weld
    (expect-eq !>('snapshot-expired') !>((json-text expired 'status')))
    (expect-eq !>('ok') !>((json-text retry 'status')))
    (expect-eq !>(1) !>((lent (json-rows retry 'stacks'))))
    (expect-eq !>('not-found') !>((json-text again 'status')))
    (expect-eq !>(b+%.n) !>((json-field again 'complete')))
  ==
::
++  test-read-validation-and-minimum-budget
  ^-  tang
  =/  query  read-query
  =/  missing  (peek-read ag query(kind %card, stack `%absent))
  =/  invalid  (peek-read ag query(kind %stack, card `%bad-scope))
  =/  malformed-page  (need ((soft json) (peek-noun ag /x/agent-read/not-a-query)))
  =/  oversized
    (peek-read ag query(cursor `(rep 3 (reap 17.000 'x'))))
  =/  long=@tas  (rep 3 (reap 128 'a'))
  =.  query  query(kind %question, stack `long, card `long, id `long, max-bytes 1.024)
  =/  first  (peek-read ag query)
  =/  unchanged  (peek-read ag query(since `(json-text first 'watermark')))
  ;:  weld
    (expect-eq !>('not-found') !>((json-text missing 'status')))
    (expect-eq !>(b+%.n) !>((json-field missing 'complete')))
    (expect-eq !>('invalid-query') !>((json-text invalid 'status')))
    (expect-eq !>('invalid-query') !>((json-text malformed-page 'status')))
    (expect-eq !>('invalid-query') !>((json-text oversized 'status')))
    (expect-eq !>(%.y) !>((lte (met 3 (en:json:html oversized)) 32.768)))
    (expect-eq !>(%.y) !>((lte (met 3 (en:json:html unchanged)) 1.024)))
  ==
::
++  test-foreign-retries-need-files
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =/  check
    |=  [locator=@t act=action]
    =.  core  (do core [%add-context-source %clay [%stack ~zod %s1 ~] %clay 'File' locator ''])
    =^  moves  core  (run core act)
    =/  source  (~(got by contexts:(peek-ai core)) %clay)
    ;:  weld
      (expect-eq !>([%failed 'remote-file-required']) !>([status error]:source))
      (expect-eq !>(~) !>((passes moves)))
      (expect-eq !>(~) !>(outstanding-keens:(saved core)))
    ==
  ;:  weld
    (check '/~nec/base' [%retry-context-source %clay])
    (check '/~nec/base' [%refresh-context-source %clay])
    (check '/~nec/base/image/png' [%retry-context-source %clay])
    (check '/~nec/base/image/png' [%refresh-context-source %clay])
  ==
::
++  test-manifest-fact-at-deadline
  ^-  tang
  =/  core  (do ag [%fetch-remote-manifest ~nec])
  =/  fact=sign:agent:gall
    [%fact %noun !>([%0 `(list manifest-entry)`~[[/notes/txt 'Notes' %txt 10]]])]
  =^  expired  core  (on-agent:(when core (add fixed-now ~s45)) /shared-manifest/~nec fact)
  =/  failed  (~(got by remote-manifests:(saved core)) ~nec)
  =^  later  core  (on-arvo:core /shared-manifest-timeout/~nec wake)
  ;:  weld
    (expect-eq !>([0 *@da ~]) !>(failed))
    (expect-eq !>(~[[%pass /shared-manifest/~nec %agent [~nec %seer] %leave ~]]) !>((passes expired)))
    (expect-eq !>(~) !>((passes later)))
  ==
::
++  test-reload-expires-only-overdue-browses
  ^-  tang
  =/  core  (do ag [%fetch-remote-manifest ~nec])
  =.  core  (do (when core (add fixed-now ~s10)) [%fetch-remote-manifest ~bud])
  =/  pending  remote-manifests:(saved core)
  =/  shell  (when ag (add fixed-now ~s45))
  =^  moves  shell  (on-load:shell on-save:core)
  =/  restored  (saved shell)
  =^  again  shell  (on-load:shell on-save:shell)
  =/  twice  (saved shell)
  =^  delayed  shell  (on-arvo:shell /shared-manifest-timeout/~nec wake)
  =/  binds  (passes -:on-init:ag)
  =/  leave=card:agent:gall  [%pass /shared-manifest/~nec %agent [~nec %seer] %leave ~]
  ;:  weld
    %+  expect-eq
      !>((~(put by pending) ~nec [0 *@da ~]))
    !>(remote-manifests.restored)
    (expect-eq !>((weld binds ~[leave])) !>((passes moves)))
    (expect-eq !>(binds) !>((passes again)))
    (expect-eq !>(~) !>((passes delayed)))
    (expect-eq !>(restored) !>(twice))
  ==
::
++  test-manifest-timeout-follows-current-browse
  ^-  tang
  =/  core  (do ag [%fetch-remote-manifest ~nec])
  =.  core  +:(on-agent:core /shared-manifest/~nec [%kick ~])
  =.  core  (at-time core (add fixed-now ~s10))
  =.  core  (do core [%fetch-remote-manifest ~nec])
  =/  pending  (~(got by remote-manifests:(saved core)) ~nec)
  =.  core  (at-time core (add fixed-now ~s45))
  =^  old  core  (on-arvo:core /shared-manifest-timeout/~nec wake)
  =/  kept  (~(got by remote-manifests:(saved core)) ~nec)
  =.  core  (when core (add fixed-now ~s55))
  =^  expired  core  (on-arvo:core /shared-manifest-timeout/~nec wake)
  =/  failed  (~(got by remote-manifests:(saved core)) ~nec)
  =^  late  core  (on-arvo:core /shared-manifest-timeout/~nec wake)
  =^  reply  core
    (on-agent:core /shared-manifest/~nec [%fact %noun !>([%0 `(list manifest-entry)`~[[/notes/txt 'Late' %txt 10]]])])
  ;:  weld
    (expect-eq !>((add fixed-now ~s10)) !>(at.pending))
    (expect-eq !>(pending) !>(kept))
    (expect-eq !>(~) !>((passes old)))
    (expect-eq !>(*@da) !>(at.failed))
    (expect-eq !>(~[[%pass /shared-manifest/~nec %agent [~nec %seer] %leave ~]]) !>((passes expired)))
    (expect-eq !>(~) !>((passes late)))
    (expect-eq !>(failed) !>((~(got by remote-manifests:(saved core)) ~nec)))
    (expect-eq !>(~) !>((passes reply)))
  ==
::
++  pending-shared-file
  ^-  [core=agent:gall gen=@ta]
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%add-context-source %file [%stack ~zod %s1 ~] %clay 'File' '/~nec/base/fixture/txt' ''])
  [core (scot %ud generation:(~(got by contexts:(peek-ai core)) %file))]
::
++  test-shared-file-fact-versions
  ^-  tang
  =/  [core=agent:gall gen=@ta]  pending-shared-file
  =/  reply
    |=  fact=sign:agent:gall
    ^-  [context-status (unit acquired-context)]
    =/  peer  ~(. core %*(. bol src ~nec))
    =.  peer  +:(on-agent:peer /shared-fetch/file/[gen] fact)
    =/  st  (saved peer)
    =/  source  (~(got by contexts.st) %file)
    :-  status.source
    ?~  snapshot.source  ~
    =/  snap  (~(got by snapshots.evidence.st) u.snapshot.source)
    `[(~(got by blobs.evidence.st) blob.snap) coverage.snap origin-revision.snap]
  =/  file=acquired-context  ['Notes' %full `'42']
  ;:  weld
    (expect-eq !>([%ready `['Notes' %full ~]]) !>((reply [%fact %noun !>([%0 'File' %txt 'Notes'])])))
    (expect-eq !>([%ready `file]) !>((reply [%fact %noun !>([%1 'File' %txt file])])))
    (expect-eq !>([%failed ~]) !>((reply [%fact %noun !>([%0 'File' %txt ''])])))
    (expect-eq !>([%failed ~]) !>((reply [%fact %noun !>([%0 'File' %txt (lsh [3 131.072] 'x')])])))
    (expect-eq !>([%failed ~]) !>((reply [%fact %noun !>([%1 'File' %txt file(coverage %listing)])])))
    (expect-eq !>([%failed ~]) !>((reply [%fact %noun !>([%2 'File' %txt 'Notes'])])))
  ==
::
::  These wains are also a full file reply and an empty manifest.
::  Only the %noun facts should succeed; either mark ends both watches.
::
++  test-shared-reply-marks
  ^-  tang
  =/  [core=agent:gall gen=@ta]  pending-shared-file
  =.  core  (do core [%fetch-remote-manifest ~nec])
  =/  wire  /shared-fetch/file/[gen]
  =/  file=wain  ~['\01' 'File' 'txt' 'Notes' 'full']
  =/  listing=wain  ~['']
  =/  reply
    |=  =mark
    =/  peer  ~(. core %*(. bol src ~nec))
    =^  read  peer  (on-agent:peer wire [%fact mark !>(file)])
    =^  browse  peer  (on-agent:peer /shared-manifest/~nec [%fact mark !>(listing)])
    =/  st  (saved peer)
    =/  source  (~(got by contexts.st) %file)
    =/  manifest  (~(got by remote-manifests.st) ~nec)
    [status.source ?=(^ snapshot.source) manifest (passes (weld read browse))]
  =/  leaves
    :~  [%pass wire %agent [~nec %seer] %leave ~]
        [%pass /shared-manifest/~nec %agent [~nec %seer] %leave ~]
    ==
  ;:  weld
    (expect-eq !>([%ready %.y [1 fixed-now ~] leaves]) !>((reply %noun)))
    (expect-eq !>([%failed %.n [0 *@da ~] leaves]) !>((reply %txt)))
  ==
::
++  test-reload-settles-shared-file-deadline
  ^-  tang
  =/  [core=agent:gall gen=@ta]  pending-shared-file
  =/  due  (add fixed-now ~m2)
  =/  early  (at-time core (sub due ~s1))
  =/  wire  /shared-timeout/file/[gen]
  =/  timely  +:(on-arvo:(when core due) wire wake)
  =/  shell  (when ag due)
  =^  moves  shell  (on-load:shell on-save:early)
  =/  restored  (saved shell)
  =/  job  (need (peek-work shell %context %root %file))
  =^  again  shell  (on-load:shell on-save:shell)
  =^  delayed  shell  (on-arvo:shell wire wake)
  =/  binds  (passes -:on-init:ag)
  =/  leave=card:agent:gall  [%pass /shared-fetch/file/[gen] %agent [~nec %seer] %leave ~]
  ;:  weld
    (expect-eq !>((saved core)) !>((saved early)))
    (expect-eq !>(%failed) !>(status:(~(got by contexts.restored) %file)))
    (expect-eq !>(%failed) !>(execution.job))
    (expect-eq !>(~) !>(outstanding-keens.restored))
    ::  The wake updates versions, summaries and scoped indexes too.
    (expect-eq !>(%.y) !>(=(restored (saved timely))))
    (expect-eq !>((weld binds ~[leave])) !>((passes moves)))
    (expect-eq !>(binds) !>((passes again)))
    (expect-eq !>(~) !>((passes delayed)))
  ==
::
++  test-shared-file-fact-at-deadline
  ^-  tang
  =/  [core=agent:gall gen=@ta]  pending-shared-file
  =/  acquired=acquired-context  ['Notes' %full ~]
  =/  fact=sign:agent:gall  [%fact %noun !>([%1 'File' %txt acquired])]
  =/  peer  ~(. core %*(. bol src ~nec, now (add fixed-now ~m2)))
  =^  cards  peer  (on-agent:peer /shared-fetch/file/[gen] fact)
  =.  core  ~(. peer bol)
  =/  file  (~(got by contexts:(peek-ai core)) %file)
  =^  later  core  (on-arvo:(when core (add fixed-now ~m2)) /shared-timeout/file/[gen] wake)
  ;:  weld
    (expect-eq !>(%failed) !>(status.file))
    (expect-eq !>(~) !>(snapshot.file))
    (expect-eq !>(~[[%pass /shared-fetch/file/[gen] %agent [~nec %seer] %leave ~]]) !>((passes cards)))
    (expect-eq !>(~) !>((passes later)))
  ==
::
::  each way a source on another ship is fetched watches the publisher's
::  file for the source's current generation, with a two-minute timer on
::  that generation, and records the fetch as outstanding: adding the
::  source, retrying it after its timer failed it, refreshing it loaded
::
++  test-shared-fetch-follows-the-generation
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack one' ~])
  =/  shared
    |=  cards=(list card:agent:gall)
    ^-  (list card:agent:gall)
    %+  skim  cards
    |=  =card:agent:gall
    ?=([%pass [?(%shared-fetch %shared-timeout) *] *] card)
  =/  fetch
    |=  gen=@ud
    ^-  (list card:agent:gall)
    :~  [%pass /shared-fetch/clay/(scot %ud gen) %agent [~nec %seer] %watch /shared-context/file/base/fixture/txt]
        [%pass /shared-timeout/clay/(scot %ud gen) %arvo %b %wait (add fixed-now ~m2)]
    ==
  =/  generation
    |=  c=agent:gall
    ^-  @ud
    generation:(~(got by contexts:(peek-ai c)) %clay)
  =^  added  core
    (run core [%add-context-source %clay [%stack ~zod %s1 ~] %clay 'Clay' '/~nec/base/fixture/txt' ''])
  =/  first  (generation core)
  =^  timed-out  core  (on-arvo:core /shared-timeout/clay/(scot %ud first) wake)
  =/  failed  status:(~(got by contexts:(peek-ai core)) %clay)
  =^  repeated  core  (on-arvo:core /shared-timeout/clay/(scot %ud first) wake)
  =^  retried  core  (run core [%retry-context-source %clay])
  =/  second  (generation core)
  =^  stale  core  (on-arvo:core /shared-timeout/clay/(scot %ud first) wake)
  =.  core  (take-clay core %clay second 'Clay text')
  =/  loaded  status:(~(got by contexts:(peek-ai core)) %clay)
  =^  refreshed  core  (run core [%refresh-context-source %clay])
  =/  third  (generation core)
  =/  stopped  (do core [%cancel-work [%context ~zod %root %clay]])
  =/  late  (take-clay stopped %clay third 'Too late')
  =/  retired  (do core [%retire-operation-epoch ~])
  ;:  weld
    (expect-eq !>((fetch first)) !>((shared added)))
    (expect-eq !>(%failed) !>(failed))
    (expect-eq !>(~[[%pass /shared-fetch/clay/(scot %ud first) %agent [~nec %seer] %leave ~]]) !>((shared timed-out)))
    (expect-eq !>(~) !>((shared repeated)))
    (expect-eq !>(~) !>((shared stale)))
    (expect-eq !>((fetch second)) !>((shared retried)))
    (expect-eq !>(%ready) !>(loaded))
    (expect-eq !>((fetch third)) !>((shared refreshed)))
    (expect-eq !>(%.y) !>(&((lth first second) (lth second third))))
    (expect-eq !>(~) !>((~(get by outstanding-keens:(saved stopped)) %clay)))
    (expect-eq !>(~) !>((~(get by outstanding-keens:(saved retired)) %clay)))
    (expect-eq !>(contexts:(peek-ai stopped)) !>(contexts:(peek-ai late)))
    %+  expect-eq  !>(`(unit keen-track)``[~nec /base/fixture/txt fixed-now])
    !>((~(get by outstanding-keens:(saved core)) %clay))
  ==
::
++  test-shared-file-watch-ends-once
  ^-  tang
  =/  [core=agent:gall gen=@ta]  pending-shared-file
  =/  wire  /shared-fetch/file/[gen]
  =/  leave=card:agent:gall  [%pass wire %agent [~nec %seer] %leave ~]
  =/  moves  |=(act=action (passes -:(run core act)))
  =/  peer  ~(. core %*(. bol src ~nec))
  =/  invalid  -:(on-agent:peer wire [%fact %noun !>(~)])
  =/  acquired=acquired-context  ['Notes' %full ~]
  =/  fact=sign:agent:gall  [%fact %noun !>([%1 'File' %txt acquired])]
  =^  first  peer  (on-agent:peer wire fact)
  =/  repeated  -:(on-agent:peer wire fact)
  ;:  weld
    (expect-eq !>(~) !>((moves [%rename-context-source %file 'Renamed'])))
    (expect-eq !>(~[leave]) !>((moves [%cancel-work [%context ~zod %root %file]])))
    (expect-eq !>(~[leave]) !>((moves [%retire-operation-epoch ~])))
    (expect-eq !>(~[leave]) !>((moves [%remove-context-source %file])))
    (expect-eq !>(~[leave]) !>((moves [%delete-stack ~zod %s1])))
    (expect-eq !>(~[leave]) !>((passes invalid)))
    (expect-eq !>(~[leave]) !>((passes first)))
    (expect-eq !>(~) !>((passes repeated)))
  ==
::
++  test-publisher-removal-stops-sources
  ^-  tang
  =/  peer  stack-feed-peer
  =/  wire  /import/~nec/shared
  =/  core  +:(on-agent:ag wire [%fact %seer-stack !>((need (peek-stack peer %shared)))])
  =/  scope=context-scope  [%stack ~nec %shared `%c1]
  =.  core  (do core [%add-context-source %web scope %web 'Page' 'https://example.com/page' ''])
  =.  core  (do core [%add-context-source %file scope %clay 'File' '/~nec/base/notes/txt' ''])
  =.  core  (do core [%add-context-source %card [%stack ~nec %shared `%c2] %note 'Sibling' '' 'Sibling'])
  =.  core  (do core [%add-context-source %stack [%stack ~nec %shared ~] %note 'Parent' '' 'Parent'])
  =.  peer  (do peer [%delete-item %shared %c1])
  =/  next  (need (peek-stack peer %shared))
  =/  check
    |=  [fact=cage whole=?]
    =/  [moves=(list card:agent:gall) after=agent:gall]  (on-agent:core wire [%fact fact])
    =/  sources  contexts:(peek-ai after)
    =/  live  |=(id=@tas active:(~(got by sources) id))
    =/  repeated  -:(on-agent:after wire [%fact fact])
    =/  leave=card:agent:gall  [%pass /shared-fetch/file/0 %agent [~nec %seer] %leave ~]
    ;:  weld
      (expect-eq !>([%.n %.n !whole !whole]) !>([(live %web) (live %file) (live %card) (live %stack)]))
      (expect-eq !>(~[(request-wire core %context %web 1)]) !>((cancels moves)))
      (expect-eq !>(%.y) !>((lien moves |=(c=card:agent:gall =(c leave)))))
      (expect-eq !>(~) !>(outstanding-keens:(saved after)))
      (expect-eq !>(~) !>((passes repeated)))
    ==
  ;:  weld
    (check [%seer-stack !>(next)] %.n)
    (check [%seer-primary-delta !>([%update-stack ~nec next])] %.n)
    (check [%seer-primary-delta !>([%delete-stack ~nec %shared])] %.y)
  ==
::
++  test-remote-delete-archives-exact-scope
  ^-  tang
  =/  core  (do ag [%new-stack %shared 'Here' ~])
  =/  peer  ~(. seer-agent %*(. bol our ~nec, src ~nec))
  =.  peer  (do peer [%new-stack %shared 'There' ~])
  =.  peer  (do peer [%new-item ~nec ~nec %shared %c1 'Card' *perm-config 'front' 'back'])
  =/  source  (need (peek-stack peer %shared))
  =.  core  +:(on-agent:core /import/~nec/shared [%fact %seer-stack !>(source)])
  =.  core  (do core [%add-context-source %here [%stack ~zod %shared ~] %note 'Local' '' 'Here'])
  =.  core  (do core [%add-context-source %there [%stack ~nec %shared ~] %note 'Remote' '' 'There'])
  =.  core  (do core [%add-context-source %card [%stack ~nec %shared `%c1] %note 'Card' '' 'Card text'])
  =/  before  contexts:(peek-ai core)
  =.  core  +:(on-agent:core /import/~nec/shared [%fact %seer-primary-delta !>([%delete-stack ~nec %shared])])
  =/  after  contexts:(peek-ai core)
  ;:  weld
    (expect-eq !>(%.n) !>((~(has by stack-subs:(saved core)) [~nec %shared])))
    (expect-eq !>(%.n) !>(active:(~(got by after) %there)))
    (expect-eq !>(%.n) !>(active:(~(got by after) %card)))
    (expect-eq !>((~(got by before) %here)) !>((~(got by after) %here)))
    (expect-eq !>(snapshot:(~(got by before) %card)) !>(snapshot:(~(got by after) %card)))
  ==
::
::  Unlink exact owner/card scopes, retaining the immutable queued input.
::  A late response for an unlinked fetch changes nothing.
::
++  test-source-deletion-retains-history-and-fences-completion
  ^-  tang
  =/  core  (do ag [%new-stack %shared 'Local' ~])
  =.  core  (do core [%new-stack %other 'Unrelated' ~])
  =.  core  (do core [%new-item ~zod ~zod %shared %c1 'Card' *perm-config 'front' 'back'])
  =.  core  (do core [%new-item ~zod ~zod %shared %c2 'Sibling' *perm-config 'sibling' 'back'])
  =/  peer  shared-peer
  =/  remote-stack  (need (peek-stack peer %shared))
  =.  core  +:(on-agent:core /import/~nec/shared [%fact %seer-stack !>(remote-stack)])
  =.  core  (connect core %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%add-context-source %note [%stack ~zod %shared ~] %note 'Note' '' 'Historical note'])
  =.  core  (do core [%add-context-source %file [%stack ~zod %shared `%c1] %file 'File' 'fixture.txt' 'Historical file'])
  =.  core  (do core [%add-context-source %clay [%stack ~zod %shared `%c1] %clay 'Clay' '/~nec/base/fixture/txt' ''])
  =/  clay  (~(got by contexts:(peek-ai core)) %clay)
  =.  core  (take-clay core %clay generation.clay 'Historical Clay')
  =.  core  (do core [%add-context-source %web-stack [%stack ~zod %shared ~] %web 'Stack web' 'https://example.invalid/stack' ''])
  =.  core  (do core [%add-context-source %web-card [%stack ~zod %shared `%c1] %web 'Card web' 'https://example.invalid/card' ''])
  =.  core  (do core [%add-context-source %sibling [%stack ~zod %shared `%c2] %note 'Sibling' '' 'Sibling evidence'])
  =.  core  (do core [%add-context-source %other [%stack ~zod %other ~] %note 'Other' '' 'Other evidence'])
  =.  core  (do core [%add-context-source %remote [%stack ~nec %shared ~] %note 'Remote' '' 'Remote evidence'])
  =.  core  (do core [%set-context-egress %note (silt ~[%codex])])
  =.  core  (do core [%set-context-egress %file (silt ~[%codex])])
  =.  core  (do core [%set-context-egress %clay (silt ~[%codex])])
  ::  Signed out, a question keeps its frozen packet and waits for a provider.
  =.  core  (do-noun core [%clear-account %codex])
  =/  selections=(list evidence-selection)
    ~[[%note 0 ~ %.y %.y] [%file 0 ~ %.y %.y] [%clay 0 ~ %.y %.y]]
  =.  core  (do core [%ask-card %queued ~zod %shared %c1 %ask profile 'Explain' selections 65.536 32.768])
  =/  before  (peek-ai core)
  =/  question  (~(got by questions.before) %queued)
  =/  queued  (need (peek-work core %question %root %queued))
  =/  packet  (need packet.question)
  =/  prompt  (json-text (peek-packet core packet) 'canonical_prompt')
  =.  core  (do core [%refresh-context-source %clay])
  =.  clay  (~(got by contexts:(peek-ai core)) %clay)
  =^  removed-card  core  (run core [%delete-item %shared %c1])
  =/  card-deleted  (peek-ai core)
  =^  removed-stack  core  (run core [%delete-stack ~zod %shared])
  =/  stack-deleted  (peek-ai core)
  =^  late-card  core  (on-arvo:core (request-wire core %context %web-card 1) (finished 200 ~ 'Late card bytes'))
  =^  late-stack  core  (on-arvo:core (request-wire core %context %web-stack 1) (finished 200 ~ 'Late stack bytes'))
  =^  late-wake  core  (on-arvo:core (deadline-wire core %context %web-card 1) wake)
  =.  core  (take-clay core %clay generation.clay 'Late Clay bytes')
  =/  after  (peek-ai core)
  =/  archived-work  (need (peek-work core %context %root %web-card))
  =/  note  (~(got by contexts.before) %note)
  =/  file  (~(got by contexts.before) %file)
  =/  old-clay  (~(got by contexts.before) %clay)
  =/  sibling  (~(got by contexts.before) %sibling)
  ::  The queued packet remains a live dependency past the collection cutoff.
  =.  core  (at-time core (add fixed-now ~d31))
  =.  core  (do core [%collect-retained ~])
  =/  query  read-query
  =/  pending  (peek-read core query(kind %context, status `%pending))
  ;:  weld
    (expect-eq !>(%pending) !>(status.question))
    (expect-eq !>(%queued) !>(execution.queued))
    (expect-eq !>(%working) !>(status:(~(got by contexts.before) %web-stack)))
    (expect-eq !>(%working) !>(status:(~(got by contexts.before) %web-card)))
    (expect-eq !>(%.n) !>(active:(~(got by contexts.card-deleted) %file)))
    (expect-eq !>(%.n) !>(active:(~(got by contexts.card-deleted) %clay)))
    (expect-eq !>(%.n) !>(active:(~(got by contexts.card-deleted) %web-card)))
    (expect-eq !>((~(got by contexts.before) %note)) !>((~(got by contexts.card-deleted) %note)))
    (expect-eq !>((~(got by contexts.before) %web-stack)) !>((~(got by contexts.card-deleted) %web-stack)))
    (expect-eq !>((~(got by contexts.before) %sibling)) !>((~(got by contexts.card-deleted) %sibling)))
    (expect-eq !>(%.n) !>(active:(~(got by contexts.after) %note)))
    (expect-eq !>(%.n) !>(active:(~(got by contexts.after) %web-stack)))
    (expect-eq !>(%.n) !>(active:(~(got by contexts.after) %sibling)))
    (expect-eq !>((~(got by contexts.before) %other)) !>((~(got by contexts.after) %other)))
    (expect-eq !>((~(got by contexts.before) %remote)) !>((~(got by contexts.after) %remote)))
    (expect-eq !>(~[(request-wire core %context %web-card 1)]) !>((cancels removed-card)))
    (expect-eq !>(~[(request-wire core %context %web-stack 1)]) !>((cancels removed-stack)))
    (expect-eq !>(~) !>((passes late-wake)))
    (expect-eq !>(~) !>((passes late-card)))
    (expect-eq !>(~) !>((passes late-stack)))
    (expect-eq !>(~) !>(snapshot:(~(got by contexts.after) %web-card)))
    (expect-eq !>(~) !>(snapshot:(~(got by contexts.after) %web-stack)))
    (expect-eq !>(%cancelled) !>(execution.archived-work))
    (expect-eq !>(contexts.stack-deleted) !>(contexts.after))
    (expect-eq !>(evidence.stack-deleted) !>(evidence.after))
    (expect-eq !>(~) !>((json-rows pending 'contexts')))
    (expect-eq !>(prompt) !>((json-text (peek-packet core packet) 'canonical_prompt')))
    (expect-eq !>('Historical note') !>((json-text (peek-snapshot core (need snapshot.note) 15) 'text')))
    (expect-eq !>('Historical file') !>((json-text (peek-snapshot core (need snapshot.file) 15) 'text')))
    (expect-eq !>('Historical Clay') !>((json-text (peek-snapshot core (need snapshot.old-clay) 15) 'text')))
    (expect-eq !>('purged') !>((json-text (peek-snapshot core (need snapshot.sibling) 16) 'status')))
    (expect-eq !>(~) !>((peek-stack core %shared)))
    (expect-eq !>(%.y) !>(?=(^ (peek-stack core %other))))
  ==
::
++  test-indexed-context-history
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'One' ~])
  =/  scope=context-scope  [%stack ~zod %s1 ~]
  =.  core  (do core [%add-context-source %old scope %note 'Old' '' 'Text'])
  =.  core  (do core [%remove-context-source %old])
  =.  core
    =/  remaining=@ud  64
    |-
    ?:  =(0 remaining)  core
    =/  id=@tas  (cat 3 'note-' (scot %ud remaining))
    =.  core  (do core [%add-context-source id scope %note 'Note' '' 'Text'])
    $(remaining (dec remaining))
  =.  core  (do core [%new-stack %other 'Two' ~])
  =.  core  (do core [%add-context-source %outside [%stack ~zod %other ~] %note 'Other' '' 'Text'])
  =.  core  (do core [%remove-context-source %outside])
  =/  query  %*(. read-query kind %context, context `scope, limit 64, max-bytes 262.144)
  =/  ids
    |=  page=json
    (turn (json-rows page 'contexts') |=(row=json (json-text row 'context_id')))
  =/  first  (peek-read core query)
  =/  cursor  (json-field first 'next_cursor')
  =/  rest=(list @t)
    ?.  ?=([%s *] cursor)  ~
    (ids (peek-read core query(cursor `p.cursor)))
  =/  all-ids  (weld (ids first) rest)
  =/  wrong-status  (peek-read core query(id `%old, status `%ready))
  =/  wrong-scope  (peek-read core query(id `%old, context `[%stack ~zod %other ~]))
  =/  ready  query(status `%ready, limit 32)
  =/  active  (peek-read core ready)
  =/  next  ready(cursor `(json-text active 'next_cursor'))
  =/  live  (weld (ids active) (ids (peek-read core next)))
  =/  archived  query(status `%archived)
  =/  deleted  (do core [%delete-stack ~zod %s1])
  =/  history  (peek-read deleted archived)
  =/  more  (peek-read deleted archived(cursor `(json-text history 'next_cursor')))
  ;:  weld
    (expect-eq !>('ok') !>((json-text first 'status')))
    (expect-eq !>(1) !>((lent rest)))
    (expect-eq !>(65) !>((lent ~(tap in (sy all-ids)))))
    (expect-eq !>(~['old']) !>((ids (peek-read core query(id `%old, status `%archived)))))
    (expect-eq !>(~['note-1']) !>((ids (peek-read core query(id `%note-1, status `%ready)))))
    (expect-eq !>(32) !>((lent (ids active))))
    (expect-eq !>(64) !>((lent live)))
    (expect-eq !>((~(del in (sy all-ids)) 'old')) !>((sy live)))
    (expect-eq !>(~['old']) !>((ids (peek-read core archived))))
    (expect-eq !>('snapshot-expired') !>((json-text (peek-read core next(status `%archived)) 'status')))
    (expect-eq !>('snapshot-expired') !>((json-text (peek-read deleted next) 'status')))
    (expect-eq !>(all-ids) !>((weld (ids history) (ids more))))
    (expect-eq !>('not-found') !>((json-text wrong-status 'status')))
    (expect-eq !>('not-found') !>((json-text wrong-scope 'status')))
  ==
::
++  test-scoped-context-status-after-archive
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'One' ~])
  =/  scope=context-scope  [%stack ~zod %s1 ~]
  =.  core  (do core [%add-context-source %note scope %note 'Note' '' 'Text'])
  =.  core  (do core [%remove-context-source %note])
  =/  query  %*(. read-query kind %context, context `scope)
  =/  archived  (peek-read core query(status `%archived))
  =/  ready  (peek-read core query(status `%ready))
  ;:  weld
    (expect-eq !>(1) !>((lent (json-rows archived 'contexts'))))
    (expect-eq !>(0) !>((lent (json-rows ready 'contexts'))))
  ==
::
::  Normal deletion archives eagerly; inject only the missing-parent fixture.
::
++  test-orphan-sweep-is-exact-and-idempotent
  ^-  tang
  =/  core  (do ag [%new-stack %orphan 'Orphan fixture' ~])
  =.  core  (do core [%new-stack %keep 'Keep' ~])
  =.  core  (do core [%add-context-source %orphan [%stack ~zod %orphan ~] %note 'Orphan' '' 'Retained orphan'])
  =.  core  (do core [%add-context-source %keep [%stack ~zod %keep ~] %note 'Keep' '' 'Keep evidence'])
  =/  peer  ~(. seer-agent %*(. bol our ~nec, src ~nec))
  =.  peer  (do peer [%new-stack %orphan 'Other owner' ~])
  =/  remote-stack  (need (peek-stack peer %orphan))
  =.  core  +:(on-agent:core /import/~nec/orphan [%fact %seer-stack !>(remote-stack)])
  =.  core  (do core [%add-context-source %remote [%stack ~nec %orphan ~] %note 'Remote' '' 'Remote evidence'])
  =.  core  (do core [%add-context-source %fetch [%stack ~zod %orphan ~] %clay 'Pending' '/~nec/base/fixture/txt' ''])
  =.  core  (do core [%add-context-source %other [%stack ~zod %keep ~] %clay 'Other' '/~nec/base/other/txt' ''])
  =/  pending  outstanding-keens:(saved core)
  =/  before  (peek-ai core)
  =/  source  (~(got by contexts.before) %orphan)
  ::  Preserve the current saved vase/mold ([%4 seer-state]); remove the
  ::  first state field's parent
  ::  without invoking deletion. This is not an old-state migration fixture.
  =/  snapshot  on-save:core
  =.  snapshot  snapshot(q [%4 (~(del by stacks.before) %orphan) +>.q.snapshot])
  =.  core  +:(on-load:ag snapshot)
  =.  core  (do core [%archive-orphan-contexts ~])
  =/  swept  (peek-ai core)
  =/  archived  (~(got by contexts.swept) %orphan)
  =/  remaining  outstanding-keens:(saved core)
  =/  version  (peek-version core %context ~zod %root %orphan)
  =.  core  (do core [%archive-orphan-contexts ~])
  =/  repeated  (peek-ai core)
  =/  query  read-query
  =/  history  (peek-read core query(kind %context, id `%orphan, status `%archived))
  =/  history-rows  (json-rows history 'contexts')
  =/  historical=json  ?~(history-rows o+~ i.history-rows)
  ;:  weld
    (expect-eq !>(%.y) !>((~(has by pending) %fetch)))
    (expect-eq !>(%.n) !>((~(has by remaining) %fetch)))
    (expect-eq !>((~(got by pending) %other)) !>((~(got by remaining) %other)))
    (expect-eq !>(%.n) !>(active.archived))
    (expect-eq !>(+(generation.source)) !>(generation.archived))
    (expect-eq !>((~(got by contexts.before) %keep)) !>((~(got by contexts.swept) %keep)))
    (expect-eq !>((~(got by contexts.before) %remote)) !>((~(got by contexts.swept) %remote)))
    (expect-eq !>(swept) !>(repeated))
    (expect-eq !>(version) !>((peek-version core %context ~zod %root %orphan)))
    (expect-eq !>('ok') !>((json-text history 'status')))
    (expect-eq !>(s+'archived') !>((json-field historical 'status')))
    (expect-eq !>(s+'ready') !>((json-field historical 'acquisition_status')))
    (expect-eq !>(b+%.n) !>((json-field historical 'active')))
    (expect-eq !>(s+'~zod') !>((json-field historical 'owner')))
    (expect-eq !>(s+(scot %ux (need snapshot.source))) !>((json-field historical 'snapshot_ref')))
    (expect-eq !>(a+~) !>((json-field historical 'legal_next_actions')))
    (expect-eq !>(%.y) !>((lte (met 3 (en:json:html history)) 32.768)))
    (expect-eq !>('Retained orphan') !>((json-text (peek-snapshot core (need snapshot.source) 15) 'text')))
  ==
::
::  Rejection suppresses identical inputs, not the underlying factual claim.
::
++  test-proposal-rejection-deduplicates-without-disproof
  ^-  tang
  =/  [core=agent:gall profile=assistant-model]  (prepared-capture 'Stack')
  =/  session  (~(got by captures:(peek-ai core)) %cap)
  =/  source  (~(got by contexts:(peek-ai core)) %source)
  =/  citations=(list evidence-citation)  ~[[(need snapshot.source) 0 6 'Source']]
  =/  stack-version  (peek-version core %stack ~zod %root %s1)
  =/  stage
    |=  [id=@tas card=@tas front=@t rationale=@t packet=(unit @ux) citations=(list evidence-citation)]
    ^-  action
    =/  fences=(list entity-precondition)
      ~[[[%stack ~zod %root %s1] stack-version %.n %.n] [[%card ~zod %s1 card] ~ %.y %.y]]
    [%stage-card %cap id %s1 card 'Candidate' front 'back' rationale 'Source' 'Owner' 'Goal' 'Claim' 'New' 'Caveat' packet citations fences]
  =.  core  (do core (stage %p1 %c1 'front' 'First rationale' packet.session citations))
  ::  Keep the capture open so later suppression is not a closed-session no-op.
  =.  core  (do core (stage %keep %keeper 'Different front' 'Keep open' packet.session citations))
  =.  session  (~(got by captures:(peek-ai core)) %cap)
  =/  first  (~(got by proposals.session) %p1)
  ::  Removing the evidence prevents approval, not rejection. Disposing
  ::  of one purged proposal must leave its sibling in the capture.
  =/  purged  (do core [%purge-evidence (silt ~[(need snapshot.source)])])
  =/  reject  (command-for purged [%reject-proposal %cap %p1 ~])
  =.  purged  (do-command purged reject)
  =/  remaining  (~(got by captures:(peek-ai purged)) %cap)
  =/  tombstone  (~(got by artifacts.learning:(peek-ai purged)) (need artifact.first))
  =.  core  (do core [%reject-proposal %cap %p1 ~])
  =/  rejected  (peek-ai core)
  =/  original  (~(got by artifacts.learning.rejected) (need artifact.first))
  =/  repeat  (command-for core [%reject-proposal %cap %p1 `'That must be false'])
  =.  core  (do-command core repeat)
  =/  duplicate-one  (command-for core (stage %p2 %c2 'front' 'Renamed and reworded' packet.session citations))
  =.  core  (do-command core duplicate-one)
  =/  duplicate-two  (command-for core (stage %p3 %c3 'front' 'Another rationale' packet.session citations))
  =.  core  (do-command core duplicate-two)
  =/  suppressed  (peek-ai core)
  =/  proposals  (~(got by captures.suppressed) %cap)
  ::  A fresh source revision is new evidence, not automatic factual disproof.
  =.  core  (do core [%refresh-context-source %source])
  =.  source  (~(got by contexts:(peek-ai core)) %source)
  =.  citations  ~[[(need snapshot.source) 0 6 'Source']]
  =.  core  (do core [%prepare-capture %cap profile ~[[%source 0 ~ %.y %.y]] 65.536 32.768])
  =.  session  (~(got by captures:(peek-ai core)) %cap)
  =/  restage  (command-for core (stage %fresh %c1 'front' 'Reconsider with fresh evidence' packet.session citations))
  =.  core  (do-command core restage)
  =.  session  (~(got by captures:(peek-ai core)) %cap)
  =/  fresh  (~(got by proposals.session) %fresh)
  =/  st  (saved core)
  =/  preview  (proposal-preview:effects ~zod fixed-now stacks.st versions.operating.st fresh evidence.st learning.st)
  =.  core  (do core [%approve-proposal %cap %fresh digest.preview])
  =/  after  (peek-ai core)
  =/  approved  (~(got by artifacts.learning.after) (need artifact.fresh))
  =/  card  (~(got by items:(need (peek-stack core %s1))) %c1)
  ;:  weld
    (expect-eq !>('ok') !>((json-text (peek-receipt purged reject) 'status')))
    (expect-eq !>([%open 1]) !>([status.remaining rejected.remaining]))
    (expect-eq !>((silt ~[%keep])) !>(~(key by proposals.remaining)))
    (expect-eq !>([%rejected %.n ~]) !>([decision.tombstone available.tombstone draft.tombstone]))
    (expect-eq !>('blocked') !>((json-text (peek-receipt core repeat) 'status')))
    (expect-eq !>('rejected-identical') !>((json-text (peek-receipt core duplicate-one) 'reason')))
    (expect-eq !>('rejected-identical') !>((json-text (peek-receipt core duplicate-two) 'reason')))
    (expect-eq !>(%open) !>(status.proposals))
    (expect-eq !>(1) !>(rejected.proposals))
    (expect-eq !>(%.n) !>((~(has by proposals.proposals) %p2)))
    (expect-eq !>(%.n) !>((~(has by proposals.proposals) %p3)))
    (expect-eq !>(artifacts.learning.rejected) !>(artifacts.learning.suppressed))
    (expect-eq !>(stacks.rejected) !>(stacks.suppressed))
    (expect-eq !>(%rejected) !>(decision.original))
    (expect-eq !>(~) !>(reason.original))
    (expect-eq !>(%.y) !>(available.original))
    (expect-eq !>(~) !>(observations.learning.suppressed))
    (expect-eq !>('ok') !>((json-text (peek-receipt core restage) 'status')))
    (expect-eq !>(original) !>((~(got by artifacts.learning.after) id.original)))
    (expect-eq !>(`id.original) !>(prior.approved))
    (expect-eq !>(%approved) !>(decision.approved))
    (expect-eq !>('front') !>((clean-body:effects front.content.card)))
    (expect-eq !>('back') !>((clean-body:effects back.content.card)))
    (expect-eq !>('Source') !>((json-text (peek-snapshot core snapshot:(snag 0 citations.original) 6) 'text')))
  ==
::
::  +saved: the agent's state as +on-save keeps it
::
++  saved
  |=  core=agent:gall
  ^-  seer-state
  +:(need ((soft ,[%4 seer-state]) q:on-save:core))
::  +show: GET the review page as the owner's browser does; the page
::  records when it first showed its head card. the core comes back
::  under +bol, so a later +do acts as the operator: eyre's bowl names
::  /eyre, which may not issue operator commands
::
++  show
  |=  core=agent:gall
  ^-  [simple-payload:http agent:gall]
  =/  sent  (send core owner %'GET' '/apps/seer/review' ~ ~)
  [-.sent (agent-via +.sent bol)]
::
++  test-review-empty-navigation
  ^-  tang
  =/  page  -:(show ag)
  =/  html  (trip q:(need data.page))
  =/  session  (slag (need (find "<section id=\"session\"" html)) html)
  =/  tag  (scag (need (find ">" session)) session)
  =/  done  (slag (need (find "<div class=\"review-done\"" session)) session)
  =/  links  (scag (need (find ">" done)) done)
  =/  link  "href=\"/apps/seer/stacks\">Open library</a>"
  =/  second  (slag (add (need (find link done)) (lent link)) done)
  ;:  weld
    (expect-eq !>(%.y) !>(?=(^ (find "<html lang=\"en\"" html))))
    (expect-eq !>(%.y) !>(?=(^ (find "hx-select=\"#session\"" tag))))
    (expect-eq !>(%.y) !>(?=(^ (find "hx-disinherit=\"hx-select-oob\"" tag))))
    (expect-eq !>(%.y) !>(?=(^ (find "hx-target=\"#seer-app\"" links))))
    (expect-eq !>(%.y) !>(?=(^ (find "hx-select=\"#seer-app\"" links))))
    (expect-eq !>(%.y) !>(?=(^ (find "hx-push-url=\"true\"" links))))
    (expect-eq !>(%.y) !>(?=(^ (find link second))))
  ==
::
::  HTMX preserves a draft by textarea ID. It may follow a refresh,
::  but not another stack's card with the same local name.
::
++  test-question-draft-identity
  ^-  tang
  =/  core  (connect ag %codex)
  =/  make
    |=  name=@tas
    =/  parent  (do core [%new-stack name 'Stack' ~])
    (do parent [%new-item ~zod ~zod name %c1 'Card' *perm-config 'front' 'back'])
  =/  draft-id
    |=  agent=agent:gall
    =/  page  -:(show agent)
    =/  html  (trip q:(need data.page))
    =/  tag  "id=\"ask-"
    =/  rest  (slag (add (need (find tag html)) (lent tag)) html)
    (crip (scag (need (find "\"" rest)) rest))
  =/  first  (make %s1)
  =/  refreshed  (do first [%edit-stack %s1 'Renamed'])
  =/  id  (draft-id first)
  ;:  weld
    (expect-eq !>(id) !>((draft-id refreshed)))
    (expect-eq !>(%.n) !>(=(id (draft-id (make %s2)))))
  ==
::  +stacks-json: /seer/stacks.json as the owner's client reads it
::
++  stacks-json
  |=  core=agent:gall
  ^-  json
  =/  res  -:(send core owner %'GET' '/seer/stacks.json' ~ ~)
  (need (de:json:html q:(need data.res)))
::  +head-revision-of: the head-revision /seer/stacks.json returns
::
++  head-revision-of
  |=  core=agent:gall
  ^-  @t
  (json-text (stacks-json core) 'head-revision')
::  +form-values: every value a page gives inputs named .name
::
++  form-values
  |=  [res=simple-payload:http name=tape]
  ^-  (list @t)
  =/  html  (trip q:(need data.res))
  =/  tag  "name=\"{name}\" value=\""
  =|  out=(list @t)
  |-  ^-  (list @t)
  =/  at  (find tag html)
  ?~  at  (flop out)
  =/  rest  (slag (add u.at (lent tag)) html)
  =/  stop  (need (find "\"" rest))
  $(out [(crip (scag stop rest)) out], html (slag stop rest))
::
++  question-stack-page
  |=  core=agent:gall
  ^-  manx
  =/  st  (saved core)
  %:  render:index
    ~zod  fixed-now  ~  ~  stacks.st  ~  ~  questions.st  contexts.st  evidence.st
    models.st  ~  ~  ~  ~  [%stack ~zod %s1]  ~  ~  ~  ~  ~  ~  ~
    operating.st  learning.st  (page-accounts:oa accounts.st fixed-now)  %.n
  ==
::
++  test-recreated-card-does-not-inherit-history
  ^-  tang
  =/  core  (connect navigation %codex)
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%ask-card %q1 ~zod %s1 %c1 %edit profile 'Revise the port card' ~ 65.536 32.768])
  =.  core  +:(on-arvo:core (request-wire core %question %q1 1) (finished 429 ~ 'slow down'))
  =.  core  (do core [%answered-item ~zod %s1 %c1 %good])
  =.  core  (do core [%raise-item ~zod %s1 %c1])
  =/  before  (saved core)
  =/  old  (~(got by questions.before) %q1)
  ?>  ?=(%failed status.old)
  =/  visible
    |=  c=agent:gall
    ^-  [? ? ? ?]
    =/  page  -:(show c)
    =/  review  (trip q:(need data.page))
    =/  stack  (en-xml:html (question-stack-page c))
    :^  ?=(^ (find "Review history" review))
        ?=(^ (find "Revise the port card" review))
        ?=(^ (find "Review history" stack))
        ?=(^ (find "Revise the port card" stack))
  =/  replace
    |=  c=agent:gall
    (do c [%new-item ~zod ~zod %s1 %c1 'Starboard' *perm-config 'other' 'right'])
  =/  fresh  (replace (do core [%delete-item %s1 %c1]))
  =/  gone  (do core [%delete-stack ~zod %s1])
  =/  rebuilt  (replace (do gone [%new-stack %s1 'New stack' ~]))
  =/  retry  (command-for fresh [%retry-card-question %q1])
  =/  after  fresh
  =^  moves  after  (on-poke:fresh %seer-action !>(retry))
  =/  receipt  (peek-receipt after retry)
  =/  refused  (~(got by questions:(saved after)) %q1)
  =/  missing
    (load-state before(questions (~(put by questions.before) %q1 old(packet ~))))
  =/  blocked  (do missing [%retry-card-question %q1])
  ;:  weld
    (expect-eq !>([%.y %.y %.y %.y]) !>((visible core)))
    (expect-eq !>([%.n %.n %.n %.n]) !>((visible fresh)))
    (expect-eq !>([%.n %.n %.n %.n]) !>((visible rebuilt)))
    (expect-eq !>([%.y %.n %.y %.n]) !>((visible missing)))
    (expect-eq !>('packet-unavailable') !>(response:(~(got by questions:(saved blocked)) %q1)))
    (expect-eq !>(questions.before) !>(questions:(saved fresh)))
    (expect-eq !>(observations.learning.before) !>(observations.learning:(saved fresh)))
    (expect-eq !>('blocked') !>((json-text receipt 'status')))
    (expect-eq !>('content-conflict') !>((json-text receipt 'reason')))
    (expect-eq !>([%failed 1 packet.old]) !>([status.refused attempt.refused packet.refused]))
    (expect-eq !>(~) !>((requests moves)))
    (expect-eq !>((peek-stack fresh %s1)) !>((peek-stack after %s1)))
  ==
::
++  stack-swap
  |=  [core=agent:gall url=@t]
  ^-  simple-payload:http
  =/  res  -:(send core owner %'GET' url ~[['hx-request' 'true']] ~)
  ?>  =(200 (status res))
  ?>  =(`'HX-Request' (get-header:http 'vary' headers.response-header.res))
  res
::
++  test-stack-poll-fragments
  ^-  tang
  =/  base  '/apps/seer/stack/~zod/s1'
  =/  check
    |=  [core=agent:gall query=@t id=tape waiting=?]
    ^-  tang
    =/  remote  =("remote-files" id)
    =/  url  (cat 3 base query)
    =/  escaped  (en-xml:html ;/((trip url)))
    =/  full  (stack-swap core ?:(remote (cat 3 base '?remote=~nec') base))
    =/  res  (stack-swap core url)
    =/  page  (trip q:(need data.full))
    =/  markup  (trip q:(need data.res))
    =/  doc  (need (de-xml:html (crip (slag (lent "<!doctype html>") markup))))
    =/  body  (snag 1 c.doc)
    ?>  =(3 (lent c.body))
    =/  region  (snag 2 c.body)
    ::  Compare both counters and every returned form byte for byte.
    =/  same
      |=  node=manx
      ?=(^ (find (en-xml:html node) page))
    =/  ops  (form-values res "operation-id")
    =/  epochs  (form-values res "idempotency-epoch")
    =/  epoch  (peek-epoch core)
    ;:  weld
      (expect-eq !>(%.y) !>((same (snag 0 c.body))))
      (expect-eq !>(%.y) !>((same (snag 1 c.body))))
      (expect-eq !>(%.y) !>(?=(^ (find "id=\"review-count\"" markup))))
      (expect-eq !>(%.y) !>(?=(^ (find "id=\"inbox-count\"" markup))))
      (expect-eq !>(%.y) !>(?=(^ (find "id=\"{id}\"" markup))))
      (expect-eq !>(waiting) !>(?=(^ (find "hx-trigger=\"every 2s\"" markup))))
      (expect-eq !>(waiting) !>(?=(^ (find "hx-get=\"{escaped}\"" markup))))
      (expect-eq !>(waiting) !>(?=(^ (find "hx-select=\"#{id}\"" markup))))
      (expect-eq !>(%.y) !>(?:(=("questions-" (scag 10 id)) (levy c.region same) (same region))))
      (expect-eq !>(!remote) !>(?=(^ ops)))
      (expect-eq !>((lent ops)) !>((lent epochs)))
      (expect-eq !>(%.y) !>((levy ops |=(op=@t ?=(^ (slaw %ux op))))))
      (expect-eq !>(%.y) !>((levy epochs |=(e=@t =(e epoch)))))
    ==
  =/  poll-id
    |=  [kind=tape key=*]
    (skip "{kind}-{(scow %ux (sham key))}" |=(ch=@t =('.' ch)))
  =/  question  core:connected-question
  =/  done  +:(on-arvo:question (request-wire question %question %q1 1) (finished 429 ~ 'slow down'))
  =/  sources  core:pending-shared-file
  =/  file  (~(got by contexts:(saved sources)) %file)
  =.  sources  (do sources [%new-item ~zod ~zod %s1 %c1 'Card' *perm-config 'front' 'back'])
  =.  sources  (do sources [%add-context-source %extra [%stack ~zod %s1 `%c1] %clay 'Extra' locator.file ''])
  =/  extra  (~(got by contexts:(saved sources)) %extra)
  =/  ready  (take-clay sources %file generation.file 'Stack file')
  =.  ready  (take-clay ready %extra generation.extra 'Card file')
  =/  pending  (do navigation [%fetch-remote-manifest ~nec])
  =/  fact=sign:agent:gall  [%fact %noun !>([%0 `(list manifest-entry)`~[[/notes/txt 'Notes' %txt 10]]])]
  =/  listed  +:(on-agent:pending /shared-manifest/~nec fact)
  =/  history  (poll-id "questions" [~zod %s1 %c1])
  =/  stack-id  (poll-id "sources" [~zod %s1 ~])
  =/  card-id  (poll-id "sources" [~zod %s1 `%c1])
  ;:  weld
    (check question '?fragment=questions&item=c1' history %.y)
    (check done '?fragment=questions&item=c1' history %.n)
    (check sources '?fragment=sources' stack-id %.y)
    (check ready '?fragment=sources' stack-id %.n)
    (check sources '?fragment=sources&item=c1' card-id %.y)
    (check ready '?fragment=sources&item=c1' card-id %.n)
    (check pending '?remote=~nec&fragment=remote' "remote-files" %.y)
    (check listed '?remote=~nec&fragment=remote' "remote-files" %.n)
  ==
::
++  test-stack-poll-validation
  ^-  tang
  =/  core  core:connected-question
  =/  base  '/apps/seer/stack/~zod/s1'
  =/  poll  '?fragment=questions&item=c1'
  =/  full  (stack-swap core base)
  =/  fallback
    |=  query=@t
    (expect-eq !>(%.y) !>(=(full (stack-swap core (cat 3 base query)))))
  =/  native  |=(url=@t -:(send core owner %'GET' url ~ ~))
  =/  denied
    |=  who=[ship ?]
    (status -:(send core who %'GET' (cat 3 base poll) ~[['hx-request' 'true']] ~))
  =/  other  '/apps/seer/stack/~nec/s1'
  ;:  weld
    (fallback '?fragment=unknown')
    (fallback '?fragment=questions')
    (fallback '?fragment=sources&item=bad%2Fid')
    (fallback '?fragment=questions&item=missing')
    (fallback '?fragment=sources&item=')
    (fallback '?fragment=sources&fragment=sources')
    (fallback '?fragment=questions&item=c1&item=c1')
    (fallback '?fragment=remote')
    (expect-eq !>(%.y) !>(=((native base) (native (cat 3 base poll)))))
    (expect-eq !>(%.y) !>(=((stack-swap core other) (stack-swap core (cat 3 other poll)))))
    (expect-eq !>([307 307]) !>([(denied guest) (denied forged)]))
  ==
::
++  test-stack-poll-size
  ^-  tang
  =/  file  (~(got by contexts:(saved core:pending-shared-file)) %file)
  =/  core  (do (bulk-follow 100) [%add-context-source %file [%stack ~nec %bulk ~] %clay 'File' locator.file ''])
  =/  full  (stack-swap core '/apps/seer/stack/~nec/bulk')
  =/  part  (stack-swap core '/apps/seer/stack/~nec/bulk?fragment=sources')
  =/  small  (need data.part)
  ;:  weld
    (expect-eq !>(%.y) !>(?=(^ (find "hx-trigger=\"every 2s\"" (trip q.small)))))
    (expect-eq !>(%.y) !>((gth p:(need data.full) (mul 20 p.small))))
  ==
::
++  test-stack-polls-leave-composers-alone
  ^-  tang
  =/  core  +:(web-source core:connected-question %page 'https://example.com/a')
  =/  doc  (question-stack-page core)
  =/  body  (en-xml:html (snag 1 c.doc))
  =/  html  body
  =/  targets=(list ?)
    |-
    =/  at  (find "hx-trigger=\"every 2s\"" html)
    ?~  at  ~
    =/  rest  (slag u.at html)
    =/  end  (need (find ">" rest))
    =/  tag  (scag end rest)
    =/  prefix  "hx-select=\"#"
    =/  value  (slag (add (need (find prefix tag)) (lent prefix)) tag)
    =/  id  (scag (need (find "\"" value)) value)
    =/  attr  " id=\"{id}\""
    =/  after  (slag (add (need (find attr body)) (lent attr)) body)
    :-  ?&  ?=(^ (find "hx-target=\"this\"" tag))
            ?=(^ (find "hx-push-url=\"false\"" tag))
            ?=(^ (find "hx-disinherit=\"hx-select-oob\"" tag))
            ?=(~ (find "." id))
            ?=(~ (find attr after))
        ==
    $(html (slag end rest))
  (expect-eq !>(~[%.y %.y]) !>(targets))
::
++  test-cancel-returns-to-stack
  ^-  tang
  =/  core  core:connected-question
  =.  core  +:(web-source core %page 'https://example.com/a')
  =/  html  (en-xml:html (question-stack-page core))
  =/  returns=(list ?)
    |-
    =/  at  (find "action=\"/apps/seer/actions/cancel-work\"" html)
    ?~  at  ~
    =/  rest  (slag u.at html)
    =/  end  (need (find "</form>" rest))
    =/  form  (scag end rest)
    :-  ?&  ?=(^ (find "name=\"owner\" value=\"~zod\"" form))
            ?=(^ (find "name=\"stack\" value=\"s1\"" form))
            ?=(~ (find "name=\"return\" value=\"inbox\"" form))
        ==
    $(html (slag end rest))
  =/  profile  (~(got by models:(peek-ai core)) %codex-test)
  =.  core  (do core [%ask-card %q2 ~zod %s1 %c1 %ask profile 'Explain' ~ 65.536 32.768])
  =/  check
    |=  [kind=entity-kind id=@tas]
    =/  job  (need (peek-work core kind %root id))
    =/  cmd  (command-for core [%cancel-work [kind ~zod %root id]])
    =/  result  (peek-receipt (do-command core cmd) cmd)
    [execution.job (json-text result 'status') (json-text result 'effect')]
  ;:  weld
    (expect-eq !>([%queued 'ok' 'none']) !>((check %question %q2)))
    (expect-eq !>([%running 'ok' 'none']) !>((check %context %page)))
    (expect-eq !>(~[%.y %.y]) !>(returns))
  ==
::
::  +post-answer: POST a grade form for .rev as operation .op to .url,
::  citing .revision as head-revision if there is one; the response,
::  every card, and the next core, back under +bol as +show's is
::
++  post-answer
  |=  [core=agent:gall url=@t op=@t rev=review answer=@t revision=(unit @t)]
  ^-  [res=simple-payload:http cards=(list card:agent:gall) core=agent:gall]
  =/  body=@t
    %-  crip
    ;:  weld
      "owner="  (scow %p who.rev)
      "&stack="  (trip stack.rev)
      "&item="  (trip item.rev)
      "&answer="  (trip answer)
      ?~(revision "" (weld "&head-revision=" (trip u.revision)))
      "&idempotency-epoch="  (trip (peek-epoch core))
      "&operation-id="  (trip op)
    ==
  =/  sent  (exchange core owner %'POST' url ~ `[(met 3 body) body])
  [res.sent cards.sent (agent-via core.sent bol)]
::  +answer-form: the review page's grade form for .rev, on the
::  conditional answer route; ~ leaves head-revision out
::
++  answer-form
  |=  [core=agent:gall op=@t rev=review answer=@t revision=(unit @t)]
  (post-answer core '/apps/seer/actions/conditional-answer' op rev answer revision)
::  +plain-answer: an old page's grade form for .rev, on the plain
::  answer route, with no head-revision
::
++  plain-answer
  |=  [core=agent:gall op=@t rev=review answer=@t]
  (post-answer core '/apps/seer/actions/answer' op rev answer ~)
::  +answer-receipt: the receipt of answer form .op, looked up with the
::  digest the ship gives grading .rev .grade citing .revision. when the
::  field is absent this is ~ on the plain route and '' on the
::  conditional route. another payload's receipt, or the
::  same payload citing another revision, cannot pass for it
::
++  answer-receipt
  |=  [core=agent:gall op=@t rev=review grade=recall-grade revision=(unit @t)]
  ^-  json
  =/  act=action  [%answered-item who.rev stack.rev item.rev grade]
  =/  cmd  (make-command (slav %da (peek-epoch core)) op act)
  (peek-receipt core cmd(digest (payload-digest revision act)))
::  +pokes: the pokes .cards send to an agent. the card is matched by
::  its type: a mold with a vase in it rebuilds the vase's whole type,
::  which takes most of a minute
::
++  pokes
  |=  cards=(list card:agent:gall)
  ^-  (list [wire=path destination=[ship=@p app=@tas] mark=@tas body=vase])
  %+  murn  cards
  |=  c=card:agent:gall
  ?.  ?=([%pass * %agent * %poke *] c)  ~
  `[p.c [ship.q.c name.q.c] cage.task.q.c]
::  +copies: count agent pokes to catch a deferred copy
::
++  copies
  |=  cards=(list card:agent:gall)
  ^-  @ud
  (lent (pokes cards))
::  +review-timers: the review-schedule waits .cards set; a recorded
::  answer to one of our cards sets one
::
++  review-timers
  |=  cards=(list card:agent:gall)
  ^-  (list [wire=path at=@da])
  (skim (waits cards) |=([w=path *] ?=([%review-schedule *] w)))
++  test-pre-epoch-stack-json
  ^-  tang
  =/  peer  ~(. seer-agent %*(. bol our ~nec, src ~nec))
  =.  peer  (do peer [%new-stack %shared 'Old stack' ~])
  =/  source  (need (peek-stack peer %shared))
  ?>  ?=(%.y -.info.source)
  =.  date-created.p.info.source  ~1960.1.1
  =.  last-update.source  ~1970.1.1
  =/  core  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(source)])
  =/  res  -:(send core owner %'GET' '/seer/stacks.json' ~ ~)
  ?.  =(200 (status res))  (expect-eq !>(200) !>((status res)))
  =/  body  (need (de:json:html q:(need data.res)))
  =/  row  (json-field (json-field (json-field body 'subs') 'nec') 'shared')
  =/  info  (json-field row 'info')
  ;:  weld
    (expect-eq !>(~) !>((json-field info 'date-created')))
    (expect-eq !>(n+'0') !>((json-field row 'last-update')))
    (expect-eq !>((time:enjs:format fixed-now)) !>((json-field info 'last-modified')))
  ==
::
++  peer-with-card
  |=  [who=@p id=@tas]
  ^-  agent:gall
  =/  peer  ~(. seer-agent %*(. bol our who, src who))
  =.  peer  (do peer [%new-stack %shared 'Remote stack' ~])
  (do peer [%new-item who who %shared id 'Remote card' *perm-config 'front' 'back'])
::
::  a misfiled slot still names a different card. unlike a legacy
::  copy, it must not be rebound to the local row on reload.
::
++  publisher-slots
  |=  core=agent:gall
  ^-  agent:gall
  =/  stk  (need (peek-stack core %shared))
  =/  slot  (~(got by review-items:(followed core)) %remote)
  (load-stack core stk(review-items (my ~[[%local slot]])))
::
++  followed-head
  ^-  [peer=agent:gall core=agent:gall]
  =/  peer  (peer-with-card ~nec %remote)
  =/  source  (need (peek-stack peer %shared))
  =/  core  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(source)])
  =.  core  (do core [%new-stack %shared 'Local stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %shared %local 'Local card' *perm-config 'front' 'back'])
  [peer (publisher-slots core)]
::  +follow-stack: deliver .source as ~nec's update to its stack %shared
::
++  follow-stack
  |=  [core=agent:gall source=stack]
  ^-  agent:gall
  +:(on-agent:core /import/~nec/shared [%fact %seer-primary-delta !>([%update-stack ~nec source])])
::  +follow: deliver ~nec's stack %shared, as .peer has it, as an update
::
++  follow
  |=  [core=agent:gall peer=agent:gall]
  ^-  agent:gall
  (follow-stack core (need (peek-stack peer %shared)))
::  +followed: our view of ~nec's stack %shared
::
++  followed
  |=  core=agent:gall
  ^-  stack
  (~(got by stack-subs:(saved core)) [~nec %shared])
++  stack-title
  |=  =stack
  ^-  @t
  ?>  ?=(%.y -.info.stack)
  title.p.info.stack
::  +front-of: the front of card .name in .stack, without front matter
::
++  front-of
  |=  [=stack name=@tas]
  ^-  @t
  (clean-body:effects front.content:(~(got by items.stack) name))
::
++  test-learn-route-lookups
  ^-  tang
  =/  core  rwkv-deck
  =/  fetch
    |=  suffix=@t
    -:(send core owner %'GET' (cat 3 '/seer/learn/' suffix) ~ ~)
  =/  collection  (fetch 's1.json')
  =/  single  (fetch 's1/c1.json')
  =/  states  (need (de:json:html q:(need data.collection)))
  =/  learned  (need (de:json:html q:(need data.single)))
  ;:  weld
    (expect-eq !>(200) !>((status collection)))
    (expect-eq !>(200) !>((status single)))
    (expect-eq !>(`'application/json') !>((get-header:http 'content-type' headers.response-header.single)))
    (expect-eq !>((json-field states 'c1')) !>(learned))
    (expect-eq !>(404) !>((status (fetch 'gone.json'))))
    (expect-eq !>(404) !>((status (fetch 'gone/c1.json'))))
    (expect-eq !>(404) !>((status (fetch 's1/gone.json'))))
    (expect-eq !>(404) !>((status (fetch 'Bad.json'))))
    (expect-eq !>(404) !>((status (fetch 's1/bad%2Fname.json'))))
    (expect-eq !>(404) !>((status (fetch 's1/c1/extra.json'))))
  ==
::
++  test-imported-stack-references
  ^-  tang
  =/  name  (string-to-symbol "1Deck")
  =/  core  (do ag [%new-stack name 'Deck' ~])
  =.  core  (do core [%new-item ~zod ~zod name %c1 'Card' *perm-config 'front' 'back'])
  =/  states  -:(send core owner %'GET' '/seer/learn/1deck.json' ~ ~)
  =/  card  -:(send core owner %'GET' '/seer/learn/1deck/c1.json' ~ ~)
  =/  body  (crip "ship=~nec&stack=1deck&idempotency-epoch={(trip (peek-epoch ag))}&operation-id=follow")
  =/  sent  (exchange ag owner %'POST' '/apps/seer/actions/import' ~ `(as-octs:mimes:html body))
  =/  watch=card:agent:gall  [%pass /import/~nec/[name] %agent [~nec %seer] %watch /stack/[name]]
  =/  graded  (answer-form core 'grade' [~zod name %c1] 'good' `(head-revision-of core))
  ;:  weld
    (expect-eq !>(200) !>((status states)))
    (expect-eq !>(200) !>((status card)))
    (expect-eq !>(%.y) !>((lien cards.sent |=(c=card:agent:gall =(c watch)))))
    (expect-eq !>(~) !>((peek-queue core.graded)))
    (expect-eq !>(1) !>((lent (review-timers cards.graded))))
  ==
::
++  test-imported-card-forms
  ^-  tang
  ::  A digit-leading key from a file imported before answers entered the hash.
  =/  id  (string-to-symbol "{<(sham %seer ~zod 'front' 0v1)>}")
  =/  rev  (card-in id)
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 id 'Card' *perm-config 'front' 'back'])
  =^  page  core  (show core)
  =/  shown  (head-revision-of core)
  =/  graded  (answer-form core 'grade' rev 'good' `shown)
  =/  url  (crip "/seer/learn/s1/{(trip id)}.json")
  =/  learned  -:(send core.graded owner %'GET' url ~ ~)
  ::  Raising and deleting via the stack page would also need a Clay
  ::  desk listing. Use the key the review form rendered.
  =/  key  (@tas (snag 0 (form-values page "item")))
  =/  raised  (do core.graded [%raise-item ~zod %s1 key])
  =/  plain  (plain-answer raised 'plain' rev 'good')
  =/  deleted  (do raised [%delete-item %s1 key])
  ;:  weld
    (expect-eq !>(id) !>(key))
    (expect-eq !>(200) !>((status learned)))
    (expect-eq !>(~) !>((peek-queue core.graded)))
    (expect-eq !>(1) !>((lent (review-timers cards.graded))))
    (expect-eq !>(`(list review)`~[rev]) !>((peek-queue raised)))
    (expect-eq !>(~) !>((peek-queue core.plain)))
    (expect-eq !>(~) !>(items:(need (peek-stack deleted %s1))))
  ==
::
::  Before deletion cleared first-show times, the tombstone and the
::  stamp could both be in the save. Another card is still on screen.
::
++  test-reload-forgets-deleted-card-shows
  ^-  tang
  =/  st  (saved (do rwkv-deck [%delete-item %s1 %c2]))
  =.  pending-show.st  (my ~[[(card-in %c2) fixed-now] [(card-in %c3) fixed-now]])
  =/  restored  (load-state st)
  =/  shows  pending-show:(saved restored)
  =/  next  (when restored in-one-hour)
  =.  next  (do next [%new-item ~zod ~zod %s1 %c2 'New' *perm-config 'new' 'back'])
  =.  next  (do next [%answered-item ~zod %s1 %c2 %good])
  =/  event  (need (get:revlog-on review-log:(saved next) next-review-id.st))
  ;:  weld
    (expect-eq !>(~) !>((~(get by shows) (card-in %c2))))
    (expect-eq !>(`fixed-now) !>((~(get by shows) (card-in %c3))))
    (expect-eq !>(in-one-hour) !>(shown-at.event))
  ==
::
++  test-deleted-card-forgets-first-show
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %c1 'Old' *perm-config 'old' 'back'])
  =.  core  +:(show core)
  =/  removed  (do core [%delete-item %s1 %c1])
  =/  dropped  (do core [%delete-stack ~zod %s1])
  =/  next  (when removed in-one-hour)
  =.  next  (do next [%new-item ~zod ~zod %s1 %c1 'New' *perm-config 'new' 'back'])
  =.  next  (do next [%answered-item ~zod %s1 %c1 %good])
  =/  event  (need (get:revlog-on review-log:(saved next) next-review-id:(saved core)))
  ;:  weld
    (expect-eq !>(`fixed-now) !>((~(get by pending-show:(saved core)) (card-in %c1))))
    (expect-eq !>(~) !>(pending-show:(saved removed)))
    (expect-eq !>(~) !>(pending-show:(saved dropped)))
    (expect-eq !>(in-one-hour) !>(shown-at.event))
  ==
::
::  the revision the page shows on all four grade forms is the one
::  stacks.json returns, and a form citing it grades the head as a plain
::  answer does: it logs the answer, consumes the shown stamp, moves the
::  card, and sets its review timer
::
++  test-conditional-answer-records-a-matching-grade
  ^-  tang
  =/  core  (deck-with-cards 'Stack one' ~[%c1])
  =^  page  core  (show core)
  =/  shown  (head-revision-of core)
  =/  before  (saved core)
  =/  answered  (answer-form core 'match' (card-in %c1) 'good' `shown)
  =/  after  (saved core.answered)
  =/  item  (~(got by items:(~(got by stacks.after) %s1)) %c1)
  =/  logged  (need (get:revlog-on review-log.after next-review-id.before))
  ;:  weld
    %+  expect-eq  !>(`(list @t)`~[shown shown shown shown])
    !>((form-values page "head-revision"))
    %+  expect-eq  !>(`(list @t)`~['again' 'hard' 'good' 'easy'])
    !>((form-values page "answer"))
    (expect-eq !>(200) !>((status res.answered)))
    %+  expect-eq  !>('ok')
    !>((json-text (answer-receipt core.answered 'match' (card-in %c1) %good `shown) 'status'))
    (expect-eq !>(+(next-review-id.before)) !>(next-review-id.after))
    (expect-eq !>([(card-in %c1) %good]) !>([key.logged grade.logged]))
    (expect-eq !>(%.y) !>((~(has by pending-show.before) (card-in %c1))))
    (expect-eq !>(%.n) !>((~(has by pending-show.after) (card-in %c1))))
    (expect-eq !>(1) !>(`@`box.learn.item))
    (expect-eq !>(1) !>((lent (review-timers cards.answered))))
  ==
::
::  a form citing the revision of a card that is no longer the review
::  head is refused with a conflict receipt and a 409. it leaves the
::  review log, pending-show, learning state and stacks as they were,
::  sets no timer and sends no copy. that operation stays refused once
::  the card is the head again; a new operation citing the same revision
::  is recorded. c3 and c2 were each shown as head first, so the 409
::  page, which renders c3, has no unstamped head to stamp
::
++  test-conditional-answer-refuses-a-moved-head
  ^-  tang
  =/  core  (rwkv-answered rwkv-deck ~[%c2 %c3])
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =/  c3-first  ~[[%c3 .~0.1] [%c2 .~0.2] [%c1 .~0.99]]
  =/  c2-first  ~[[%c2 .~0.1] [%c3 .~0.2] [%c1 .~0.99]]
  =/  c3-c2  `(list review)`~[(card-in %c3) (card-in %c2)]
  =/  c2-c3  `(list review)`~[(card-in %c2) (card-in %c3)]
  =/  heads
    |=  c=agent:gall
    ^-  (list review)
    (scag 2 (peek-queue c))
  =.  core  (do core (predict (head-of core) c3-first))
  =/  c3-shown  (heads core)
  =.  core  +:(show core)
  =.  core  (do core (predict (head-of core) c2-first))
  =/  c2-shown  (heads core)
  =.  core  +:(show core)
  =/  shown  (head-revision-of core)
  =.  core  (do core (predict (head-of core) c3-first))
  =/  before  (saved core)
  =/  refused  (answer-form core 'stale' (card-in %c2) 'good' `shown)
  =/  after  (saved core.refused)
  =/  receipt  (answer-receipt core.refused 'stale' (card-in %c2) %good `shown)
  =/  back  (do core.refused (predict (head-of core.refused) c2-first))
  =/  replayed  (answer-form back 'stale' (card-in %c2) 'good' `shown)
  =/  fresh  (answer-form core.replayed 'fresh' (card-in %c2) 'good' `shown)
  ;:  weld
    (expect-eq !>(c3-c2) !>(c3-shown))
    (expect-eq !>(c2-c3) !>(c2-shown))
    (expect-eq !>(c3-c2) !>((heads core.refused)))
    (expect-eq !>(409) !>((status res.refused)))
    (expect-eq !>('answered-item') !>((json-text receipt 'action')))
    (expect-eq !>('conflict') !>((json-text receipt 'status')))
    (expect-eq !>('review-head-moved') !>((json-text receipt 'reason')))
    (expect-eq !>('none') !>((json-text receipt 'effect')))
    (expect-eq !>(review-log.before) !>(review-log.after))
    (expect-eq !>(next-review-id.before) !>(next-review-id.after))
    (expect-eq !>(pending-show.before) !>(pending-show.after))
    (expect-eq !>(stacks.before) !>(stacks.after))
    (expect-eq !>(learning.before) !>(learning.after))
    (expect-eq !>(0) !>((copies cards.refused)))
    (expect-eq !>(0) !>((lent (review-timers cards.refused))))
    (expect-eq !>(c2-c3) !>((heads back)))
    (expect-eq !>(409) !>((status res.replayed)))
    (expect-eq !>(receipt) !>((answer-receipt core.replayed 'stale' (card-in %c2) %good `shown)))
    (expect-eq !>(review-log.after) !>(review-log:(saved core.replayed)))
    (expect-eq !>(200) !>((status res.fresh)))
    %+  expect-eq  !>('ok')
    !>((json-text (answer-receipt core.fresh 'fresh' (card-in %c2) %good `shown) 'status'))
    (expect-eq !>(+(next-review-id.after)) !>(next-review-id:(saved core.fresh)))
  ==
::
::  a rename of the card's stack, an edit of the card, and an answer the
::  ship recorded meanwhile each make the revision a page showed stale.
::  each change is checked before the stale form is sent; the refusal
::  logs nothing and sets no timer, and the revision the ship returns
::  after the change is accepted
::
++  test-conditional-answer-needs-the-current-revision
  ^-  tang
  =/  core  (deck-with-cards 'Stack one' ~[%c1])
  =.  core  +:(show core)
  =/  shown  (head-revision-of core)
  =/  renamed  (do core [%edit-stack %s1 'Stack two'])
  =/  edited  (do core [%edit-item ~zod %s1 %c1 'Card' *perm-config 'other front' 'back'])
  =/  graded  (do core [%answered-item ~zod %s1 %c1 %good])
  =/  ours
    |=  c=agent:gall
    ^-  stack
    (need (peek-stack c %s1))
  =/  stale
    |=  c=agent:gall
    ^-  [@ud @t @ud @ud]
    =/  sent  (answer-form c 'stale' (card-in %c1) 'good' `shown)
    :*  (status res.sent)
        (json-text (answer-receipt core.sent 'stale' (card-in %c1) %good `shown) 'reason')
        (sub next-review-id:(saved core.sent) next-review-id:(saved c))
        (lent (review-timers cards.sent))
    ==
  =/  current
    |=  c=agent:gall
    ^-  @t
    =/  revision  (head-revision-of c)
    =/  sent  (answer-form c 'current' (card-in %c1) 'good' `revision)
    (json-text (answer-receipt core.sent 'current' (card-in %c1) %good `revision) 'status')
  ;:  weld
    (expect-eq !>('Stack two') !>((stack-title (ours renamed))))
    (expect-eq !>('other front') !>((front-of (ours edited) %c1)))
    (expect-eq !>(+(next-review-id:(saved core))) !>(next-review-id:(saved graded)))
    (expect-eq !>(`(list review)`~) !>((peek-queue graded)))
    (expect-eq !>([409 'review-card-changed' 0 0]) !>((stale renamed)))
    (expect-eq !>([409 'review-card-changed' 0 0]) !>((stale edited)))
    (expect-eq !>([409 'review-head-moved' 0 0]) !>((stale graded)))
    (expect-eq !>('ok') !>((current renamed)))
    (expect-eq !>('ok') !>((current edited)))
  ==
::
::  a followed card's revision expires on a publisher edit or grade.
::  a current answer copies the card in the same event.
::
++  test-conditional-answer-covers-a-followed-card
  ^-  tang
  =/  [peer=agent:gall core=agent:gall]  followed-head
  =/  remote=review  [~nec %shared %remote]
  =.  core  +:(show core)
  =/  shown  (head-revision-of core)
  =/  edited
    %+  follow  core
    (do peer [%edit-item ~nec %shared %remote 'Remote card' *perm-config 'new front' 'back'])
  =/  renamed  (follow core (do peer [%edit-stack %shared 'Renamed stack']))
  =/  ran  (run core [%answered-item ~nec %shared %remote %good])
  =/  answered  +.ran
  =/  queue  (peek-queue answered)
  =/  stale  ?:(=(remote (snag 0 queue)) 'review-card-changed' 'review-head-moved')
  =/  before  (saved edited)
  =/  refused  (answer-form edited 'edited' remote 'good' `shown)
  =/  after  (saved core.refused)
  =/  reason
    |=  [c=agent:gall op=@t]
    ^-  [@ud @t @ud]
    =/  sent  (answer-form c op remote 'good' `shown)
    :+  (status res.sent)
      (json-text (answer-receipt core.sent op remote %good `shown) 'reason')
    (copies cards.sent)
  =/  revision  (head-revision-of edited)
  =/  current  (answer-form edited 'current' remote 'good' `revision)
  ;:  weld
    (expect-eq !>(`(list review)`~[remote]) !>((peek-queue core)))
    (expect-eq !>('front') !>((front-of (followed core) %remote)))
    (expect-eq !>('new front') !>((front-of (followed edited) %remote)))
    (expect-eq !>('Renamed stack') !>((stack-title (followed renamed))))
    (expect-eq !>(+(next-review-id:(saved core))) !>(next-review-id:(saved answered)))
    (expect-eq !>(0) !>((copies -.ran)))
    (expect-eq !>((sy `(list review)`~[remote [~zod %shared %remote]])) !>((sy queue)))
    %+  expect-eq  !>((peek-version core %card ~nec %shared %remote))
    !>((peek-version answered %card ~nec %shared %remote))
    (expect-eq !>(409) !>((status res.refused)))
    %+  expect-eq  !>('review-card-changed')
    !>((json-text (answer-receipt core.refused 'edited' remote %good `shown) 'reason'))
    (expect-eq !>(review-log.before) !>(review-log.after))
    (expect-eq !>(pending-show.before) !>(pending-show.after))
    (expect-eq !>(0) !>((copies cards.refused)))
    (expect-eq !>([409 'review-card-changed' 0]) !>((reason renamed 'renamed')))
    (expect-eq !>([409 stale 0]) !>((reason answered 'answered')))
    (expect-eq !>(200) !>((status res.current)))
    %+  expect-eq  !>('ok')
    !>((json-text (answer-receipt core.current 'current' remote %good `revision) 'status'))
    (expect-eq !>(0) !>((copies cards.current)))
    (expect-eq !>('new front') !>((front-of (need (peek-stack core.current %shared)) %remote)))
  ==
::
::  a followed card's revision covers its whole row: an update that
::  changes only the card's last-edit time, or only its last-review, by
::  less than a millisecond, makes the shown revision stale while the
::  card stays at the head. the same stack delivered again keeps it
::
++  test-conditional-answer-sees-small-followed-changes
  ^-  tang
  =/  [peer=agent:gall core=agent:gall]  followed-head
  =/  remote=review  [~nec %shared %remote]
  =/  source  (need (peek-stack peer %shared))
  =/  row  (~(got by items.source) %remote)
  =/  holding
    |=  new=item
    ^-  stack
    source(items (~(put by items.source) %remote new))
  =/  touched=item  row(last-edit.content (add last-edit.content.row ~s1))
  =/  reviewed=item  row(last-review `fixed-now)
  =/  nudged=item  row(last-review `(add fixed-now 1))
  =/  shown  (head-revision-of core)
  =/  again  (follow-stack core source)
  =/  edit-time  (follow-stack core (holding touched))
  =/  at-review  (follow-stack core (holding reviewed))
  =/  seen  (head-revision-of at-review)
  =/  review-time  (follow-stack at-review (holding nudged))
  =/  stale
    |=  [c=agent:gall revision=@t]
    ^-  [@ud @t]
    =/  sent  (answer-form c 'stale' remote 'good' `revision)
    :-  (status res.sent)
    (json-text (answer-receipt core.sent 'stale' remote %good `revision) 'reason')
  ;:  weld
    (expect-eq !>(shown) !>((head-revision-of again)))
    (expect-eq !>(`(list review)`~[remote]) !>((peek-queue edit-time)))
    (expect-eq !>(`(list review)`~[remote]) !>((peek-queue review-time)))
    (expect-eq !>([409 'review-card-changed']) !>((stale edit-time shown)))
    (expect-eq !>([409 'review-card-changed']) !>((stale review-time seen)))
  ==
::
::  a revision names the install that issued it. a reinstall starts the
::  counters over, so the same steps give the card the same version and
::  answer count under the same stack title, with a different front.
::  the old install's revision is refused there, and the new one's own
::  revision is accepted
::
++  test-conditional-answer-refuses-another-install
  ^-  tang
  =/  install
    |=  [at=@da front=@t]
    ^-  agent:gall
    =/  core  +:on-init:~(. seer-agent %*(. bol now at))
    =.  core  (do core [%new-stack %s1 'Stack one' ~])
    (do core [%new-item ~zod ~zod %s1 %c1 'Card' *perm-config front 'back'])
  =/  old  (install (sub fixed-now ~d1) 'old front')
  =/  new  (install fixed-now 'new front')
  =/  old-revision  (head-revision-of old)
  =/  new-revision  (head-revision-of new)
  =/  stale  (answer-form new 'stale' (card-in %c1) 'good' `old-revision)
  =/  own  (answer-form new 'own' (card-in %c1) 'good' `new-revision)
  ;:  weld
    %+  expect-eq  !>((peek-version old %card ~zod %s1 %c1))
    !>((peek-version new %card ~zod %s1 %c1))
    (expect-eq !>(next-review-id:(saved old)) !>(next-review-id:(saved new)))
    (expect-eq !>('old front') !>((front-of (need (peek-stack old %s1)) %c1)))
    (expect-eq !>('new front') !>((front-of (need (peek-stack new %s1)) %c1)))
    (expect-eq !>(409) !>((status res.stale)))
    %+  expect-eq  !>('review-card-changed')
    !>((json-text (answer-receipt core.stale 'stale' (card-in %c1) %good `old-revision) 'reason'))
    (expect-eq !>(review-log:(saved new)) !>(review-log:(saved core.stale)))
    (expect-eq !>(200) !>((status res.own)))
    %+  expect-eq  !>('ok')
    !>((json-text (answer-receipt core.own 'own' (card-in %c1) %good `new-revision) 'status'))
  ==
::
::  the epoch alone: once the idempotency epoch is retired, a new
::  operation citing a revision from before is refused, though the
::  stack, the card's version and the answer count are as they were.
::  the revision the ship gives in the new epoch is accepted
::
++  test-conditional-answer-needs-the-current-epoch
  ^-  tang
  =/  core  (deck-with-cards 'Stack one' ~[%c1])
  =/  shown  (head-revision-of core)
  =/  retired  (do core [%retire-operation-epoch ~])
  =/  stale  (answer-form retired 'stale' (card-in %c1) 'good' `shown)
  =/  revision  (head-revision-of retired)
  =/  current  (answer-form retired 'current' (card-in %c1) 'good' `revision)
  ;:  weld
    (expect-eq !>(%.n) !>(=((peek-epoch core) (peek-epoch retired))))
    (expect-eq !>((peek-stack core %s1)) !>((peek-stack retired %s1)))
    %+  expect-eq  !>((peek-version core %card ~zod %s1 %c1))
    !>((peek-version retired %card ~zod %s1 %c1))
    (expect-eq !>(next-review-id:(saved core)) !>(next-review-id:(saved retired)))
    (expect-eq !>(`(list review)`~[(card-in %c1)]) !>((peek-queue retired)))
    (expect-eq !>(409) !>((status res.stale)))
    %+  expect-eq  !>('review-card-changed')
    !>((json-text (answer-receipt core.stale 'stale' (card-in %c1) %good `shown) 'reason'))
    (expect-eq !>(200) !>((status res.current)))
    %+  expect-eq  !>('ok')
    !>((json-text (answer-receipt core.current 'current' (card-in %c1) %good `revision) 'status'))
  ==
::
++  test-rejects-misfiled-bulk-cards
  ^-  tang
  =/  source  (need (peek-stack stack-feed-peer %shared))
  =/  row  (~(got by items.source) %c1)
  =/  bad  source(items (~(put by items.source) %c1 row(name %c2)))
  =/  slots  source(review-items (~(put by review-items.source) %c1 row(name %c2)))
  =/  rows=items  (my ~[[%c1 row(author.content ~zod, name %c2)]])
  =/  cmd  (command-for ag [%new-stack %shared 'Stack' rows])
  =/  local  (do-command ag cmd)
  =/  first  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(bad)])
  =/  core  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(source)])
  =/  st  (saved core)
  =.  stack-subs.st  (~(put by stack-subs.st) [~nec %shared] bad)
  =/  copied  (do (load-state st) [%copy-stack ~nec %shared %.y])
  ;:  weld
    (expect-eq !>('card-name-mismatch') !>((json-text (peek-receipt local cmd) 'reason')))
    (expect-eq !>(~) !>((peek-stack local %shared)))
    (expect-eq !>(~) !>(stack-subs:(saved first)))
    (expect-eq !>(source) !>((followed (follow-stack core bad))))
    (expect-eq !>(source) !>((followed (follow-stack core slots))))
    (expect-eq !>(~) !>((peek-stack copied %shared)))
  ==
::
++  test-misfiled-row-refuses-unfenced-writes
  ^-  tang
  =/  core  (do ag [%new-stack %s1 'Stack' ~])
  =.  core  (do core [%new-item ~zod ~zod %s1 %a 'A' *perm-config 'one' 'back'])
  =.  core  (do core [%new-item ~zod ~zod %s1 %b 'B' *perm-config 'two' 'back'])
  =/  stk  (need (peek-stack core %s1))
  =/  row  (~(got by items.stk) %a)
  =.  core  (load-stack core stk(items (~(put by items.stk) %a row(name %b))))
  =/  before  (saved core)
  =/  check
    |=  [after=agent:gall receipt=json]
    ^-  tang
    =/  st  (saved after)
    ;:  weld
      (expect-eq !>('review-card-misfiled') !>((json-text receipt 'reason')))
      (expect-eq !>(stacks.before) !>(stacks.st))
      (expect-eq !>(review-log.before) !>(review-log.st))
      (expect-eq !>(learning.before) !>(learning.st))
    ==
  =/  grade  (command-for core [%answered-item ~zod %s1 %a %good])
  =/  native  (do-command core grade)
  =/  plain  (plain-answer core 'plain' (card-in %a) 'good')
  =/  edited  (do core [%edit-item ~zod %s1 %a 'A' *perm-config 'changed' 'back'])
  =/  raised  (do core [%raise-item ~zod %s1 %a])
  ;:  weld
    (check native (peek-receipt native grade))
    (check core.plain (answer-receipt core.plain 'plain' (card-in %a) %good ~))
    (expect-eq !>(stacks.before) !>(stacks:(saved edited)))
    (expect-eq !>(stacks.before) !>(stacks:(saved raised)))
  ==
::
::  a legacy edit could replace the head row without changing its
::  tracked version. the revision also hashes the row the page renders.
::
++  test-conditional-answer-covers-the-row-the-page-renders
  ^-  tang
  =/  stray=item
    (create-item:effects ~zod fixed-now [%new-item ~zod ~zod %s1 %a 'Card' *perm-config 'stray front' 'back'])
  =/  core  (do ag [%new-stack %s1 'Stack one' ~])
  =/  parent  (need (peek-stack core %s1))
  =.  core  (load-stack core parent(items (my ~[[%b stray]])))
  =.  core  (do core [%new-item ~zod ~zod %s1 %a 'Card' *perm-config 'front' 'back'])
  =.  core  +:(show core)
  =/  shown  (head-revision-of core)
  =/  stk  (need (peek-stack core %s1))
  =/  changed  (edit-item:effects ~zod fixed-now stray 'Card' 'new front' 'back')
  =/  edited  (load-stack core stk(items (~(put by items.stk) %a changed)))
  =/  refused  (answer-form edited 'stale' (card-in %a) 'good' `shown)
  =/  current  (answer-form edited 'current' (card-in %a) 'good' `(head-revision-of edited))
  ;:  weld
    (expect-eq !>(`(list review)`~[(card-in %a)]) !>((peek-queue core)))
    (expect-eq !>(`(list review)`~[(card-in %a)]) !>((peek-queue edited)))
    (expect-eq !>('front') !>((front-of (need (peek-stack core %s1)) %a)))
    (expect-eq !>('new front') !>((front-of (need (peek-stack edited %s1)) %a)))
    (expect-eq !>(409) !>((status res.refused)))
    %+  expect-eq  !>('review-card-changed')
    !>((json-text (answer-receipt core.refused 'stale' (card-in %a) %good `shown) 'reason'))
    (expect-eq !>('new front') !>((front-of (need (peek-stack core.refused %s1)) %a)))
    (expect-eq !>(review-log:(saved edited)) !>(review-log:(saved core.refused)))
    (expect-eq !>(200) !>((status res.current)))
  ==
::
::  rows filed under other cards' names: %a holds a row named %b, %b its
::  own row, and %c a row named %a, queued as the review head %a in
::  this save. a grade writes the row it reads under that row's name, so
::  grading %a would write %a's row over %b. an edit to %b after %a was
::  shown leaves %a's revision as it was; an answer citing it is refused
::  all the same, with a conflict receipt and a 409. the edit to %b
::  survives, nothing is logged, learned or scheduled, and %a keeps its
::  shown stamp. the stamp is from a minute before the answer: the 409
::  page stamps at fixed-now, so a stamp consumed and set again then
::  would look kept. the review page shows %a without grade forms
::
++  test-conditional-answer-refuses-a-misfiled-row
  ^-  tang
  =/  row
    |=  [name=@tas front=@t]
    ^-  item
    (create-item:effects ~zod fixed-now [%new-item ~zod ~zod %s1 name 'Card' *perm-config front 'back'])
  =/  rows=(map @tas item)
    (my ~[[%a (row %b 'front a')] [%b (row %b 'front b')] [%c (row %a 'front c')]])
  =/  core  (do ag [%new-stack %s1 'Stack one' ~])
  =/  stk  (need (peek-stack core %s1))
  =/  due=items  (my ~[[%a (~(got by rows) %c)]])
  =.  core  (load-stack core stk(items rows, review-items due))
  =/  shown  (head-revision-of core)
  =/  edited  (do core [%edit-item ~zod %s1 %b 'Card' *perm-config 'new front' 'back'])
  =/  earlier=@da  (sub fixed-now ~m1)
  =/  cur=seer-state  (saved edited)
  =.  pending-show.cur  (~(put by pending-show.cur) (card-in %a) earlier)
  =.  edited  +:(on-load:ag !>([%3 cur]))
  =/  before  (saved edited)
  =/  refused  (answer-form edited 'misfiled' (card-in %a) 'good' `shown)
  =/  after  (saved core.refused)
  =/  receipt  (answer-receipt core.refused 'misfiled' (card-in %a) %good `shown)
  =/  page  -:(show edited)
  =/  ours
    |=  c=agent:gall
    ^-  stack
    (need (peek-stack c %s1))
  ;:  weld
    (expect-eq !>(`(list review)`~[(card-in %a)]) !>((peek-queue edited)))
    (expect-eq !>(`@tas`%b) !>(name:(~(got by items:(ours edited)) %a)))
    (expect-eq !>('front a') !>((front-of (ours edited) %a)))
    (expect-eq !>('new front') !>((front-of (ours edited) %b)))
    (expect-eq !>(`(list @t)`~) !>((form-values page "head-revision")))
    (expect-eq !>(shown) !>((head-revision-of edited)))
    (expect-eq !>(409) !>((status res.refused)))
    (expect-eq !>('answered-item') !>((json-text receipt 'action')))
    (expect-eq !>('conflict') !>((json-text receipt 'status')))
    (expect-eq !>('review-card-misfiled') !>((json-text receipt 'reason')))
    (expect-eq !>('none') !>((json-text receipt 'effect')))
    (expect-eq !>('new front') !>((front-of (ours core.refused) %b)))
    (expect-eq !>(stacks.before) !>(stacks.after))
    (expect-eq !>(review-log.before) !>(review-log.after))
    (expect-eq !>(next-review-id.before) !>(next-review-id.after))
    (expect-eq !>(learning.before) !>(learning.after))
    %+  expect-eq  !>(`(unit @da)``earlier)
    !>((~(get by pending-show.after) (card-in %a)))
    (expect-eq !>(pending-show.before) !>(pending-show.after))
    (expect-eq !>(0) !>((lent (review-timers cards.refused))))
  ==
::
::  reviewing the stack puts our card %local in the slot, and a
::  score ranks it first. restoring the old slot puts the followed
::  card back in that slot, due after ours, and leaves our
::  card's row, version and revision as they were. the peer then edits
::  its card, which changes the followed card and leaves ours. grading
::  our card clears the slot under its name, so it would take the
::  followed card out of the queue: an answer citing the current
::  revision is refused, nothing is logged, learned or scheduled, and
::  both cards are still due. the review page then shows our card
::  without grade forms
::
++  test-conditional-answer-refuses-a-taken-review-slot
  ^-  tang
  =/  [peer=agent:gall core=agent:gall]  followed-head
  =/  ours=review  [~zod %shared %local]
  =/  theirs=review  [~nec %shared %remote]
  =.  core  (do core [%review-stack ~zod %shared])
  =.  core  (do core [%answered-item ~zod %shared %local %good])
  =.  core  (do core [%review-stack ~zod %shared])
  =.  core  (do core [%set-rwkv-config (rwkv-on 200)])
  =.  core
    %+  do  core
    :^  %rwkv-predictions  (head-of core)  pinned-artifact
    (malt ~[[`card-key`ours .~0.1]])
  =^  page  core  (show core)
  =/  shown  (head-revision-of core)
  =/  queued  (peek-queue core)
  =.  core  (publisher-slots core)
  =.  core
    %+  follow  core
    (do peer [%edit-item ~nec %shared %remote 'Remote card' *perm-config 'new front' 'back'])
  =/  reshown  -:(show core)
  =/  before  (saved core)
  =/  refused  (answer-form core 'taken' ours 'good' `shown)
  =/  after  (saved core.refused)
  =/  receipt  (answer-receipt core.refused 'taken' ours %good `shown)
  =/  plain  (plain-answer core 'plain-taken' ours 'good')
  ;:  weld
    (expect-eq !>(`(list review)`~[ours]) !>(queued))
    %+  expect-eq  !>(`(list @t)`~[shown shown shown shown])
    !>((form-values page "head-revision"))
    (expect-eq !>(`(list review)`~[ours theirs]) !>((peek-queue core)))
    (expect-eq !>(shown) !>((head-revision-of core)))
    (expect-eq !>('front') !>((front-of (need (peek-stack core %shared)) %local)))
    (expect-eq !>('new front') !>((front-of (followed core) %remote)))
    (expect-eq !>(`(list @t)`~) !>((form-values reshown "head-revision")))
    (expect-eq !>(409) !>((status res.refused)))
    (expect-eq !>('answered-item') !>((json-text receipt 'action')))
    (expect-eq !>('conflict') !>((json-text receipt 'status')))
    (expect-eq !>('review-slot-taken') !>((json-text receipt 'reason')))
    %+  expect-eq  !>('review-slot-taken')
    !>((json-text (answer-receipt core.plain 'plain-taken' ours %good ~) 'reason'))
    (expect-eq !>(stacks.before) !>(stacks:(saved core.plain)))
    (expect-eq !>('none') !>((json-text receipt 'effect')))
    (expect-eq !>(stacks.before) !>(stacks.after))
    (expect-eq !>(review-log.before) !>(review-log.after))
    (expect-eq !>(next-review-id.before) !>(next-review-id.after))
    (expect-eq !>(learning.before) !>(learning.after))
    (expect-eq !>(pending-show.before) !>(pending-show.after))
    (expect-eq !>(0) !>((lent (review-timers cards.refused))))
    (expect-eq !>(`(list review)`~[ours theirs]) !>((peek-queue core.refused)))
  ==
:::
++  test-followed-answer-refuses-an-existing-local-card
  ^-  tang
  =/  core  core:followed-head
  =.  core  (do core [%new-item ~zod ~zod %shared %remote 'Mine' *perm-config 'mine' 'back'])
  =/  before  (saved core)
  =/  cmd  (command-for core [%answered-item ~nec %shared %remote %good])
  =^  cards  core  (on-poke:core %seer-action !>(cmd))
  =/  after  (saved core)
  =/  receipt  (peek-receipt core cmd)
  ;:  weld
    (expect-eq !>('conflict') !>((json-text receipt 'status')))
    (expect-eq !>('card-id-in-use') !>((json-text receipt 'reason')))
    (expect-eq !>('none') !>((json-text receipt 'effect')))
    (expect-eq !>(0) !>((copies cards)))
    (expect-eq !>(stacks.before) !>(stacks.after))
    (expect-eq !>(review-log.before) !>(review-log.after))
    (expect-eq !>(next-review-id.before) !>(next-review-id.after))
    (expect-eq !>(learning.before) !>(learning.after))
  ==
::
::  ~nec's card is due under %nec-row, but the slot its copy needs
::  holds ~bud's card. refuse the whole answer and leave both due.
::
++  test-conditional-answer-copy-keeps-a-taken-review-slot
  ^-  tang
  =/  nec  (need (peek-stack (peer-with-card ~nec %card) %shared))
  =/  bud  (need (peek-stack (peer-with-card ~bud %card) %shared))
  =/  answered=review  [~nec %shared %card]
  =/  held=review  [~bud %shared %card]
  =/  core  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(nec)])
  =.  core  +:(on-agent:core /import/~bud/shared [%fact %seer-stack !>(bud)])
  =/  rows=(map @tas item)
    %-  my
    :~  [%nec-row (~(got by items.nec) %card)]
        [%bud-row (~(got by items.bud) %card)]
    ==
  =.  core  (do core [%new-stack %shared 'Local stack' ~])
  =/  stk  (need (peek-stack core %shared))
  =/  due  (~(put by rows) %card (~(got by rows) %bud-row))
  =.  core  (load-stack core stk(items rows, review-items due))
  =.  core  (do core [%delete-item %shared %bud-row])
  =^  page  core  (show core)
  =/  shown  (head-revision-of core)
  =/  queued  (peek-queue core)
  =/  sent  (answer-form core 'copied' answered 'good' `shown)
  =/  before  (saved core)
  =/  after  (saved core.sent)
  =/  receipt  (answer-receipt core.sent 'copied' answered %good `shown)
  =/  ours  (need (peek-stack core.sent %shared))
  ;:  weld
    (expect-eq !>(`(list review)`~[answered held]) !>(queued))
    %+  expect-eq  !>(`(list @t)`~[shown shown shown shown])
    !>((form-values page "head-revision"))
    (expect-eq !>(409) !>((status res.sent)))
    (expect-eq !>(0) !>((copies cards.sent)))
    (expect-eq !>(~) !>((review-timers cards.sent)))
    (expect-eq !>(review-log.before) !>(review-log.after))
    (expect-eq !>(next-review-id.before) !>(next-review-id.after))
    (expect-eq !>(pending-show.before) !>(pending-show.after))
    (expect-eq !>(learning.before) !>(learning.after))
    (expect-eq !>('answered-item') !>((json-text receipt 'action')))
    (expect-eq !>('conflict') !>((json-text receipt 'status')))
    (expect-eq !>('card-id-in-use') !>((json-text receipt 'reason')))
    (expect-eq !>('none') !>((json-text receipt 'effect')))
    (expect-eq !>(stacks.before) !>(stacks.after))
    (expect-eq !>(%.n) !>((~(has by items.ours) %card)))
    (expect-eq !>(~bud) !>(author.content:(~(got by review-items.ours) %card)))
    (expect-eq !>(queued) !>((peek-queue core.sent)))
  ==
::
::  the followed stack's filename is %mine. the plain answer creates
::  %shared and leaves our existing stack %mine and its queue alone.
::
++  test-answer-copy-makes-only-the-stack-it-names
  ^-  tang
  =/  source  (need (peek-stack (peer-with-card ~nec %card) %shared))
  ?>  ?=(%.y -.info.source)
  =.  filename.p.info.source  %mine
  =/  core  +:(on-agent:ag /import/~nec/shared [%fact %seer-stack !>(`stack`source)])
  =.  core  (do core [%new-stack %mine 'Local stack' ~])
  =.  core
    (do core [%new-item ~zod ~zod %mine %own 'Own card' *perm-config 'front' 'back'])
  =/  sub  (followed core)
  ?>  ?=(%.y -.info.sub)
  =/  answered=review  [~nec %shared %card]
  =/  due=review  [~zod %mine %own]
  =/  sent  (plain-answer core 'copied' answered 'good')
  =/  made  (need (peek-stack core.sent %shared))
  =/  receipt  (answer-receipt core.sent 'copied' answered %good ~)
  ;:  weld
    (expect-eq !>(%mine) !>(filename.p.info.sub))
    (expect-eq !>(~) !>((peek-stack core %shared)))
    (expect-eq !>(`(list review)`~[due]) !>((peek-queue core)))
    (expect-eq !>(200) !>((status res.sent)))
    (expect-eq !>('ok') !>((json-text receipt 'status')))
    (expect-eq !>('committed') !>((json-text receipt 'effect')))
    (expect-eq !>(n+'2') !>((json-field receipt 'after_count')))
    (expect-eq !>(0) !>((copies cards.sent)))
    (expect-eq !>((peek-stack core %mine)) !>((peek-stack core.sent %mine)))
    (expect-eq !>(`(list review)`~[due]) !>((peek-queue core.sent)))
    (expect-eq !>(%shared) !>(name.made))
    (expect-eq !>(~zod) !>(author.content:(~(got by items.made) %card)))
    (expect-eq !>(~) !>(review-items.made))
  ==
::
::  a conditional answer's digest covers the revision it cites. its
::  operation id resent citing another revision, or none, is told the id
::  belongs to different content, with a 409 on the conditional route;
::  the receipt of what was first sent is kept, and the card is graded
::  once
::
++  test-conditional-answer-digest-covers-its-revision
  ^-  tang
  =/  core  (deck-with-cards 'Stack one' ~[%c1 %c2])
  =/  queue  (peek-queue core)
  ?>  ?=([* * ~] queue)
  =/  first  (head-revision-of core)
  =/  once  (answer-form core 'same' i.queue 'good' `first)
  =/  second  (head-revision-of core.once)
  =/  other  (answer-form core.once 'same' i.queue 'good' `second)
  =/  missing  (answer-form core.other 'same' i.queue 'good' ~)
  =/  plain  (plain-answer core.missing 'same' i.queue 'good')
  =/  lookup
    |=  revision=(unit @t)
    ^-  [@t @t]
    =/  receipt  (answer-receipt core.plain 'same' i.queue %good revision)
    [(json-text receipt 'status') (json-text receipt 'reason')]
  ;:  weld
    (expect-eq !>(200) !>((status res.once)))
    (expect-eq !>(%.n) !>(=(first second)))
    (expect-eq !>(409) !>((status res.other)))
    (expect-eq !>(409) !>((status res.missing)))
    (expect-eq !>(200) !>((status res.plain)))
    (expect-eq !>(['ok' 'ok']) !>((lookup `first)))
    (expect-eq !>(['conflict' 'operation-digest-conflict']) !>((lookup `second)))
    (expect-eq !>(['conflict' 'operation-digest-conflict']) !>((lookup `'')))
    (expect-eq !>(['conflict' 'operation-digest-conflict']) !>((lookup ~)))
    (expect-eq !>(review-log:(saved core.once)) !>(review-log:(saved core.plain)))
    (expect-eq !>(+(next-review-id:(saved core))) !>(next-review-id:(saved core.plain)))
  ==
::
::  a replay of an answer the ship recorded returns that receipt and logs
::  nothing, though by then the revision it cites is stale. with nothing
::  left to review, stacks.json gives head-revision as null
::
++  test-conditional-answer-replay-keeps-its-receipt
  ^-  tang
  =/  [page=simple-payload:http core=agent:gall]  (show navigation)
  =/  shown  (snag 0 (form-values page "head-revision"))
  =/  st  (saved core)
  =/  full  (load-state st(receipt-count.operating 4.096))
  =/  blocked  (answer-form full 'blocked' (card-in %c1) 'good' `shown)
  =/  once  (answer-form core 'once' (card-in %c1) 'good' `shown)
  =/  receipt  (answer-receipt core.once 'once' (card-in %c1) %good `shown)
  =/  replayed  (answer-form core.once 'once' (card-in %c1) 'good' `shown)
  =/  moved  (do core.replayed [%new-item ~zod ~zod %s1 %c2 'Bow' *perm-config 'Which end is the bow?' 'The forward end.'])
  =/  stale  (answer-form moved 'stale-tab' (card-in %c1) 'easy' `shown)
  =/  refusal  (answer-receipt core.stale 'stale-tab' (card-in %c1) %easy `shown)
  =/  rows  (json-rows (peek-rwkv core.stale) 'revlog')
  ;:  weld
    (expect-eq !>('ok') !>((json-text receipt 'status')))
    (expect-eq !>(`(list review)`~) !>((peek-queue core.once)))
    (expect-eq !>(`json`~) !>((json-field (stacks-json core.once) 'head-revision')))
    (expect-eq !>(200) !>((status res.replayed)))
    (expect-eq !>(200) !>((status res.blocked)))
    (expect-eq !>(~) !>((get-header:http 'seer-grade' headers.response-header.res.blocked)))
    (expect-eq !>(`'accepted') !>((get-header:http 'seer-grade' headers.response-header.res.once)))
    (expect-eq !>(`'accepted') !>((get-header:http 'seer-grade' headers.response-header.res.replayed)))
    (expect-eq !>(~) !>((get-header:http 'seer-grade' headers.response-header.res.stale)))
    (expect-eq !>(receipt) !>((answer-receipt core.replayed 'once' (card-in %c1) %good `shown)))
    (expect-eq !>(review-log:(saved core.once)) !>(review-log:(saved core.replayed)))
    (expect-eq !>(409) !>((status res.stale)))
    (expect-eq !>('review-head-moved') !>((json-text refusal 'reason')))
    (expect-eq !>(~[(card-in %c2)]) !>((peek-queue core.stale)))
    (expect-eq !>(1) !>((lent rows)))
    (expect-eq !>('good') !>((json-text (snag 0 rows) 'grade')))
    (expect-eq !>('c1') !>((json-text (snag 0 rows) 'item')))
  ==
::
++  test-answer-honors-submitted-revision
  ^-  tang
  =/  core  +:(show navigation)
  =/  shown  (head-revision-of core)
  =.  core  (do core [%edit-item ~zod %s1 %c1 'Port' *perm-config 'changed' 'back'])
  =/  post
    |=  revision=@t
    (post-answer core '/apps/seer/actions/answer' 'grade' (card-in %c1) 'good' `revision)
  =/  stale  (post shown)
  =/  blank  (post '')
  =/  current  (post (head-revision-of core))
  ;:  weld
    (expect-eq !>(409) !>((status res.stale)))
    (expect-eq !>(409) !>((status res.blank)))
    (expect-eq !>((peek-stack core %s1)) !>((peek-stack core.stale %s1)))
    (expect-eq !>(review-log:(saved core)) !>(review-log:(saved core.stale)))
    (expect-eq !>(~) !>((review-timers cards.stale)))
    (expect-eq !>(200) !>((status res.current)))
    (expect-eq !>(~) !>((peek-queue core.current)))
    (expect-eq !>(1) !>((lent (review-timers cards.current))))
  ==
::
::  without a revision the plain route grades the card it names, even off
::  the review head. the conditional route refuses a form whose
::  head-revision is empty or missing, since neither matches any
::  revision, and leaves the head's shown stamp as it was
::
++  test-answer-without-revision-grades-as-before
  ^-  tang
  =/  core  (deck-with-cards 'Stack one' ~[%c1 %c2])
  =.  core  +:(show core)
  =/  queue  (peek-queue core)
  ?>  ?=([* * ~] queue)
  =/  plain  (plain-answer core 'plain' i.t.queue 'easy')
  =/  blank  (answer-form core 'blank' i.queue 'easy' `'')
  =/  missing  (answer-form core 'missing' i.queue 'easy' ~)
  =/  graded  (~(got by items:(need (peek-stack core.plain %s1))) item.i.t.queue)
  ;:  weld
    (expect-eq !>(200) !>((status res.plain)))
    %+  expect-eq  !>('ok')
    !>((json-text (answer-receipt core.plain 'plain' i.t.queue %easy ~) 'status'))
    (expect-eq !>(`(list review)`~[i.queue]) !>((peek-queue core.plain)))
    (expect-eq !>(2) !>(`@`box.learn.graded))
    (expect-eq !>(409) !>((status res.blank)))
    %+  expect-eq  !>('review-card-changed')
    !>((json-text (answer-receipt core.blank 'blank' i.queue %easy `'') 'reason'))
    (expect-eq !>(pending-show:(saved core)) !>(pending-show:(saved core.blank)))
    (expect-eq !>(409) !>((status res.missing)))
    %+  expect-eq  !>('review-card-changed')
    !>((json-text (answer-receipt core.missing 'missing' i.queue %easy `'') 'reason'))
  ==
--
