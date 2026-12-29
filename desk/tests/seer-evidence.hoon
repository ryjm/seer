/-  *seer
/+  *test, ev=seer-evidence, memory=seer-learning
|%
++  fixed-now  ~2026.9.4
++  source
  ^-  context-source
  %*  .  *context-source
    id               %note
    scope            [%capture %capture]
    kind             %note
    label            'Original label'
    locator          'local note'
    active           %.y
    egress           (sy ~[%codex])
    policy-revision  1
  ==
++  request
  ^-  packet-request
  %*  .  *packet-request
    work           [%question ~zod %root %question]
    attempt        1
    scope          [%capture %capture]
    profile        %*(. *assistant-model provider %codex)
    mode           %ask
    objective      'Explain the selected evidence.'
    selections     ~[[%note 0 ~ %.y %.n]]
    max-bytes      32.768
    excerpt-bytes  131.072
  ==
++  field
  |=  [value=json key=@t]
  ^-  json
  ?>  ?=(%o -.value)
  (~(got by p.value) key)
++  published
  (publish-snapshot:ev ~zod fixed-now source 'aéz' %full 'local note' ~ %note *evidence-state)
++  test-collect-unused-explanations
  ^-  tang
  =/  req  %*(. request selections ~)
  =/  built  (build-packet:ev ~zod fixed-now req ~ *evidence-state)
  =/  packet  packet.built
  =/  first  (record-explanation:memory ~zod fixed-now packet 'Answer' ~ %explanation *learning-state store.built ~)
  =/  id  (need id.first)
  =/  now  (add fixed-now ~d31)
  =/  cutoff  (sub now ~d30)
  =/  recent  (collect-unused:memory now fixed-now ~ ~ ~ store.built store.first)
  =/  pinned  (collect-unused:memory now cutoff (silt ~[id.packet]) ~ ~ store.built store.first)
  =/  collected  (collect-unused:memory now cutoff ~ ~ ~ store.built store.first)
  =/  retired  (~(got by artifacts.store.collected) id)
  =/  fresh  (build-packet:ev ~zod now req ~ evidence.collected)
  =/  again  (record-explanation:memory ~zod now packet.fresh 'Answer' ~ %explanation store.collected store.fresh ~)
  =/  reused  (find-reusable:memory packet.fresh ~ store.fresh ~ store.again)
  ;:  weld
    (expect-eq !>(1) !>((live-packets:ev store.built)))
    (expect-eq !>(store.first) !>(store.recent))
    (expect-eq !>(store.first) !>(store.pinned))
    (expect-eq !>([%.n '' '']) !>([available objective text]:retired))
    (expect-eq !>(0) !>(stored-bytes.store.collected))
    (expect-eq !>(0) !>((live-packets:ev evidence.collected)))
    (expect-eq !>(~) !>(error.again))
    (expect-eq !>(1) !>((live-artifacts:memory store.again)))
    (expect-eq !>('Answer') !>(text:(need reused)))
    (expect-eq !>(retired) !>((~(got by artifacts.store.again) id)))
  ==
::
++  test-collection-keeps-artifact-history
  ^-  tang
  =/  req  %*(. request selections ~)
  =/  a  (build-packet:ev ~zod fixed-now req ~ *evidence-state)
  =/  b  (build-packet:ev ~zod (add fixed-now ~s1) req ~ store.a)
  =/  c  (build-packet:ev ~zod (add fixed-now ~s2) req ~ store.b)
  =/  first  (record-explanation:memory ~zod fixed-now packet.a 'One' ~ %explanation *learning-state store.c ~)
  =/  second  (record-explanation:memory ~zod (add fixed-now ~s1) packet.b 'Two' ~ %explanation store.first store.c ~)
  =/  third  (record-explanation:memory ~zod (add fixed-now ~s2) packet.c 'Three' ~ %explanation store.second store.c ~)
  =/  kept
    (collect-unused:memory (add fixed-now ~d31) (add fixed-now ~d1) ~ ~ (silt ~[(need id.third)]) store.c store.third)
  ;:  weld
    (expect-eq !>(3) !>((live-artifacts:memory store.kept)))
    (expect-eq !>(3) !>((live-packets:ev evidence.kept)))
    (expect-eq !>(store.third) !>(store.kept))
  ==
::
::  A contract revision changes the provider-bound input and packet identity,
::  even when the request and evidence bytes are otherwise identical.
++  test-prompt-version-binds-packet-identity
  =/  first  published
  =/  sources  (~(put by *(map @tas context-source)) %note source.first)
  =/  built  (build-packet:ev ~zod fixed-now request sources store.first)
  =/  packet  packet.built
  =/  legacy
    (store-packet:ev ~zod fixed-now packet(prompt-version 1) sources store.built)
  =/  current  (packet-projection:ev packet sources store.built 32.768)
  =/  previous  (packet-projection:ev packet.legacy sources store.legacy 32.768)
  ;:  weld
    (expect-eq !>(n+'2') !>((field current 'prompt_version')))
    (expect-eq !>(n+'3') !>((field current 'schema_version')))
    (expect-eq !>(n+'3') !>((field current 'output_schema_version')))
    (expect-eq !>(%.n) !>(=((field current 'packet_ref') (field previous 'packet_ref'))))
    (expect-eq !>(%.n) !>(=((field current 'input_digest') (field previous 'input_digest'))))
    (expect-eq !>(%.n) !>(=((field current 'prompt_digest') (field previous 'prompt_digest'))))
  ==
::  Repeated identical refreshes are distinct immutable observations, but
::  share one scoped body. Archive affects selection, not pinned dispatch.
++  test-refresh-archive-revocation-and-purge
  =/  first  published
  =/  sources  (~(put by *(map @tas context-source)) %note source.first)
  =/  built  (build-packet:ev ~zod fixed-now request sources store.first)
  =/  original  (packet-projection:ev packet.built sources store.built 32.768)
  =/  advanced  source.first(active %.n, generation +(generation.source.first))
  =/  archived-only
    (packet-projection:ev packet.built (~(put by sources) %note advanced) store.built 32.768)
  =/  freshness
    |=  view=json
    =/  rows  (field view 'freshness')
    ?>  ?=(%a -.rows)
    (field (snag 0 p.rows) 'status')
  =/  refreshed
    (publish-snapshot:ev ~zod fixed-now source.first 'aéz' %full 'local note' ~ %note store.built)
  =/  archived  source.refreshed(active %.n, label 'Renamed locator')
  =/  sources  (~(put by sources) %note archived)
  =/  historical  (packet-projection:ev packet.built sources store.refreshed 32.768)
  =/  revoked  (~(put by sources) %note archived(egress ~, policy-revision 2))
  =/  old-id  (need snapshot.source.first)
  =/  old  (~(got by snapshots.store.refreshed) old-id)
  =/  other  old(scope [%capture %other])
  =/  moved  store.refreshed(snapshots (~(put by snapshots.store.refreshed) old-id other))
  =/  purged
    store.refreshed(snapshots (~(put by snapshots.store.refreshed) old-id old(available %.n)))
  =/  unavailable  (packet-projection:ev packet.built sources purged 32.768)
  ;:  weld
    (expect-eq !>(~) !>(error.first))
    (expect-eq !>(~) !>(blocked.packet.built))
    (expect-eq !>(%.n) !>(=(snapshot.source.first snapshot.source.refreshed)))
    (expect-eq !>(4) !>(stored-bytes.store.refreshed))
    (expect-eq !>(2) !>(snapshot-count.store.refreshed))
    (expect-eq !>(2) !>((~(got by blob-refs.store.refreshed) blob.old)))
    (expect-eq !>(s+'current') !>((freshness original)))
    (expect-eq !>(s+'stale') !>((freshness archived-only)))
    (expect-eq !>((field original 'canonical_prompt')) !>((field archived-only 'canonical_prompt')))
    (expect-eq !>((field original 'canonical_prompt')) !>((field historical 'canonical_prompt')))
    (expect-eq !>(~) !>((packet-egress-error:ev packet.built sources store.refreshed)))
    (expect-eq !>(`%out-of-scope) !>((packet-egress-error:ev packet.built(scope.request scope.other) sources store.refreshed)))
    (expect-eq !>(`%out-of-scope) !>((packet-egress-error:ev packet.built sources moved)))
    (expect-eq !>(`%egress-denied) !>((packet-egress-error:ev packet.built revoked store.refreshed)))
    (expect-eq !>([%s 'purged']) !>((field unavailable 'blocked_reason')))
    (expect-eq !>(~) !>((field unavailable 'canonical_prompt')))
    (expect-eq !>(`%purged) !>((validate-citations:ev packet.built ~[[old-id 1 3 'é']] purged)))
  ==
++  test-omitted-snapshot-egress
  ^-  tang
  =/  first  published
  =/  sources  (~(put by *(map @tas context-source)) %note source.first)
  ::  One byte cannot fit the first character of the selected range, é.
  =/  req  %*(. request selections ~[[%note 1 ~ %.y %.n]], excerpt-bytes 1)
  =/  built  (build-packet:ev ~zod fixed-now req sources store.first)
  =/  excluded
    (build-packet:ev ~zod fixed-now req(selections ~[[%note 1 ~ %.n %.n]]) sources store.first)
  =/  revoked  (~(put by sources) %note source.first(egress ~))
  =/  entry  (snag 0 entries.packet.built)
  ;:  weld
    (expect-eq !>([snapshot.source.first 1 1 `%budget-omitted]) !>([snapshot start end reason]:entry))
    (expect-eq !>(~) !>((packet-egress-error:ev packet.built sources store.built)))
    (expect-eq !>(`%egress-denied) !>((packet-egress-error:ev packet.built revoked store.built)))
    (expect-eq !>(~) !>((packet-egress-error:ev packet.excluded revoked store.excluded)))
  ==
::
::  Byte limits must not split a multibyte character. Optional prefix
::  selection is explicit; exactly the same mandatory range must block.
++  test-utf8-selection-and-exact-citations
  =/  first  published
  =/  sources  (~(put by *(map @tas context-source)) %note source.first)
  =/  base-request  request
  =/  limited
    (build-packet:ev ~zod fixed-now base-request(excerpt-bytes 2) sources store.first)
  =/  mandatory
    (build-packet:ev ~zod fixed-now base-request(excerpt-bytes 2, selections ~[[%note 0 ~ %.y %.y]]) sources store.first)
  =/  full  (build-packet:ev ~zod fixed-now request sources store.first)
  =/  id  (need snapshot.source.first)
  ?>  ?=(^ entries.packet.limited)
  ?>  ?=(^ entries.packet.mandatory)
  =/  entry  i.entries.packet.limited
  ;:  weld
    (expect-eq !>(~) !>(blocked.packet.limited))
    (expect-eq !>([0 1 `%budget-omitted]) !>([start.entry end.entry reason.entry]))
    (expect-eq !>(`%budget-exhausted) !>(blocked.packet.mandatory))
    (expect-eq !>(4) !>(end.i.entries.packet.mandatory))
    (expect-eq !>(~) !>((validate-citations:ev packet.full ~[[id 1 3 'é']] store.full)))
    (expect-eq !>(`%invalid-citation-range) !>((validate-citations:ev packet.full ~[[id 1 2 'é']] store.full)))
    (expect-eq !>(`%citation-mismatch) !>((validate-citations:ev packet.full ~[[id 1 3 'e']] store.full)))
    (expect-eq !>(`%unselected-citation) !>((validate-citations:ev packet.limited ~[[id 1 3 'é']] store.limited)))
    (expect-eq !>(`%unselected-citation) !>((validate-citations:ev packet.full ~[[0x0 0 1 'a']] store.full)))
  ==
::  A prefix needs omission metadata that the full excerpt does not.
++  test-complete-excerpt-fits
  ^-  tang
  =/  first  published
  =/  sources  (~(put by *(map @tas context-source)) %note source.first)
  ::  Keep max_bytes the same decimal width in the prompt.
  =/  req  %*(. request max-bytes 8.192)
  =/  roomy  (build-packet:ev ~zod fixed-now req sources store.first)
  =/  limit  prompt-bytes.packet.roomy
  =/  exact  (build-packet:ev ~zod fixed-now req(max-bytes limit) sources store.first)
  =/  short  (build-packet:ev ~zod fixed-now req(max-bytes (dec limit)) sources store.first)
  =/  entry  (snag 0 entries.packet.exact)
  ;:  weld
    (expect-eq !>(~) !>(blocked.packet.exact))
    (expect-eq !>([0 4 ~]) !>([start end reason]:entry))
    (expect-eq !>(limit) !>(prompt-bytes.packet.exact))
    (expect-eq !>(`%budget-omitted) !>(reason:(snag 0 entries.packet.short)))
  ==
::  Construct the expected trial directly from selections in canonical
::  order. Finalize it independently of the optional admission loop.
++  full-packet
  |=  [req=packet-request sources=(map @tas context-source) store=evidence-state]
  ^-  context-packet
  %*  .  *context-packet
    request         req
    created-at      fixed-now
    prompt-version  2
    schema-version  3
    entries
      %+  turn  selections.req
      |=  pick=evidence-selection
      (selection-entry:ev pick req sources store)
  ==
++  check-packet
  |=  [expected=context-packet sources=(map @tas context-source) store=evidence-state]
  ^-  tang
  =/  want  (store-packet:ev ~zod fixed-now expected sources store)
  =/  got  (build-packet:ev ~zod fixed-now request.expected sources store)
  (expect-eq !>(%.y) !>(=(want got)))
::
++  test-many-optional-excerpts
  ^-  tang
  =/  text  (crip (reap 6.400 'a'))
  =/  pub  (publish-snapshot:ev ~zod fixed-now source text %full '' ~ %note *evidence-state)
  =/  sources  (~(put by *(map @tas context-source)) %note source.pub)
  =/  picks=(list evidence-selection)
    %+  turn  (gulf 1 64)
    |=  k=@ud
    [%note (mul 100 (dec k)) `(mul 100 k) %.y %.n]
  =/  req  %*(. request selections picks, max-bytes 131.072)
  =/  full  (full-packet req sources store.pub)
  ?>  (levy entries.full included:ev)
  =/  initial
    %+  turn  entries.full
    |=  entry=packet-entry
    entry(end start.entry, reason `%budget-omitted)
  ?>  (full-trials-fit:ev full initial sources store.pub)
  =/  want  (store-packet:ev ~zod fixed-now full sources store.pub)
  =/  got  (build-packet:ev ~zod fixed-now req(selections (flop picks)) sources store.pub)
  (expect-eq !>(%.y) !>(=(want got)))
::
++  test-optional-prompt-boundary
  ^-  tang
  =/  text  'aé"\\\0a\01z'
  =/  pub  (publish-snapshot:ev ~zod fixed-now source text %full '' ~ %note *evidence-state)
  =/  sources  (~(put by *(map @tas context-source)) %note source.pub)
  =/  picks=(list evidence-selection)
    :~  [%note 0 `4 %.y %.n]
        [%note 1 ~ %.y %.n]
        [%note 2 ~ %.y %.n]
        [%note 7 ~ %.y %.y]
    ==
  =/  req  %*(. request selections picks, max-bytes 9.999)
  =/  full  (full-packet req sources store.pub)
  =/  a  (snag 0 entries.full)
  =/  b  (snag 1 entries.full)
  =/  c  (snag 2 entries.full)
  =/  d  (snag 3 entries.full)
  ?>  =(`%invalid-range reason.c)
  =/  skip  b(end start.b, reason `%budget-omitted)
  =/  trial  full(entries ~[a skip c d])
  =.  trial  trial(max-bytes.request (met 3 (prompt:ev trial store.pub)))
  =.  full  full(max-bytes.request (met 3 (prompt:ev full store.pub)))
  ?>  (packet-fits:ev trial sources store.pub)
  ::  Exercise the guard with a partially omitted second range. Completing
  ::  it drops metadata. Both endpoints fit but the middle trial does not.
  =/  prefix  b(end 7, reason `%budget-omitted)
  =/  initial  ~[a(end 0, reason `%budget-omitted) prefix c d]
  ?>  (packet-fits:ev full(entries initial) sources store.pub)
  ?>  !(packet-fits:ev full(entries ~[a prefix c d]) sources store.pub)
  ?>  (packet-fits:ev full sources store.pub)
  ?>  !(full-trials-fit:ev full initial sources store.pub)
  ;:  weld
    (check-packet full sources store.pub)
    (check-packet trial sources store.pub)
  ==
::
++  test-optional-projection-boundary
  ^-  tang
  =/  pub  published
  =/  sources  (~(put by *(map @tas context-source)) %note source.pub)
  =/  picks=(list evidence-selection)  ~[[%note 0 `3 %.y %.n] [%note 3 ~ %.y %.n]]
  =/  req  %*(. request selections picks, max-bytes 262.144)
  =/  full  (full-packet req sources store.pub)
  =/  a  (snag 0 entries.full)
  =/  b  (snag 1 entries.full)
  =/  trial  full(entries ~[a b(end start.b, reason `%budget-omitted)])
  =/  bytes
    |=  packet=context-packet
    (met 3 (en:json:html (packet-projection:ev packet sources store.pub 262.144)))
  ::  Each quote adds two bytes in the card and four in the embedded
  ::  prompt. The attempt appears only in the projection.
  =/  gap  (sub 261.120 (bytes trial))
  =.  trial
    %=  trial
      front.request    (crip (reap (div gap 6) '"'))
      attempt.request  (pow 10 (mod gap 6))
    ==
  =.  full  full(request request.trial)
  ?>  =(261.120 (bytes trial))
  ?>  (lte (met 3 (prompt:ev full store.pub)) max-bytes.request.full)
  ?>  (gth (bytes full) 261.120)
  (check-packet trial sources store.pub)
::
++  test-nul-excerpt
  ^-  tang
  =/  saved  (publish-snapshot:ev ~zod fixed-now source 'a\00\00éb' %full '' ~ %note *evidence-state)
  =/  sources  (~(put by *(map @tas context-source)) %note source.saved)
  =/  req  request
  =/  exact  (build-packet:ev ~zod fixed-now req(selections ~[[%note 0 `3 %.y %.y]]) sources store.saved)
  ::  Four bytes stop inside é. Its preceding boundary ends in two NULs.
  =/  limited  (build-packet:ev ~zod fixed-now req(excerpt-bytes 4) sources store.saved)
  =/  entry  (snag 0 entries.packet.limited)
  =/  row  (entry-json:ev entry store.limited %.y)
  =/  offset  req(selections ~[[%note 2 ~ %.y %.n]], excerpt-bytes 1)
  =/  empty  (build-packet:ev ~zod fixed-now offset sources store.saved)
  =/  skipped  (snag 0 entries.packet.empty)
  ;:  weld
    (expect-eq !>(`%invalid-range) !>(blocked.packet.exact))
    (expect-eq !>([0 1 `%budget-omitted]) !>([start end reason]:entry))
    (expect-eq !>([%s 'a']) !>((field row 'text')))
    (expect-eq !>([%n '1']) !>((field row 'included_bytes')))
    %+  expect-eq  !>([%a [%o (my ~[['start' n+'1'] ['end' n+'6']])] ~])
    !>((field row 'omitted_ranges'))
    (expect-eq !>([2 2 `%budget-omitted]) !>([start end reason]:skipped))
  ==
::
++  test-nul-snapshot
  ^-  tang
  ::  Every proper nonempty prefix except 'a' ends in NUL.
  =/  text=@t  (cat 3 'a' (lsh [3 4.096] 'z'))
  =/  saved  (publish-snapshot:ev ~zod fixed-now source text %full '' ~ %note *evidence-state)
  =/  id  (need snapshot.source.saved)
  =/  read
    |=  [start=@ud length=@ud]
    (snapshot-projection:ev id start length 2.048 store.saved)
  =/  limited  (read 0 4.098)
  =/  tail  (read 4.096 2)
  ;:  weld
    (expect-eq !>([%s 'invalid']) !>((field (read 0 2) 'status')))
    (expect-eq !>([%s 'ok']) !>((field (read 2 0) 'status')))
    (expect-eq !>([%s '\00z']) !>((field tail 'text')))
    (expect-eq !>([%n '2']) !>((field tail 'included_bytes')))
    (expect-eq !>([%s 'budget-exhausted']) !>((field limited 'status')))
    (expect-eq !>([%s 'a']) !>((field limited 'text')))
    (expect-eq !>([%n '1']) !>((field limited 'included_bytes')))
    %+  expect-eq  !>([%o (my ~[['start' n+'0'] ['end' n+'1']])])
    !>((field limited 'included_range'))
    %+  expect-eq  !>([%a [%o (my ~[['start' n+'1'] ['end' n+'4098']])] ~])
    !>((field limited 'omitted_ranges'))
  ==
::
++  test-citation-byte-length
  ^-  tang
  =/  first  (publish-snapshot:ev ~zod fixed-now source 'a\00b' %full '' ~ %note *evidence-state)
  =/  id  (need snapshot.source.first)
  =/  sources  (~(put by *(map @tas context-source)) %note source.first)
  =/  built  (build-packet:ev ~zod fixed-now request sources store.first)
  =/  wide=evidence-citation  [id 0 2 'a']
  =/  fixed  (anchor-citations:ev ~[wide] store.built)
  ;:  weld
    (expect-eq !>(`%citation-mismatch) !>((validate-citations:ev packet.built ~[wide] store.built)))
    (expect-eq !>(`%citation-mismatch) !>((validate-citations:ev packet.built ~[[id 1 2 '']] store.built)))
    (expect-eq !>(~[[id 0 1 'a']]) !>(fixed))
    (expect-eq !>(~) !>((validate-citations:ev packet.built fixed store.built)))
  ==
::
::  A model's byte offsets are advisory: a citation is moved to the quoted
::  bytes nearest its claimed start, a quote the body lacks is left alone
::  for validation to reject, and a correct citation is untouched.
++  test-citations-anchor-to-quoted-bytes
  =/  first  published
  =/  id  (need snapshot.source.first)
  =/  refreshed
    (publish-snapshot:ev ~zod fixed-now source.first 'abc abc' %full 'local note' ~ %note store.first)
  =/  twice  (need snapshot.source.refreshed)
  =/  anchored
    (anchor-citations:ev ~[[id 0 1 'é'] [id 9 10 'é'] [id 1 3 'é'] [id 0 1 'q'] [twice 5 9 'abc'] [twice 0 3 'abc']] store.refreshed)
  ;:  weld
    (expect-eq !>([id 1 3 'é']) !>((snag 0 anchored)))
    (expect-eq !>([id 1 3 'é']) !>((snag 1 anchored)))
    (expect-eq !>([id 1 3 'é']) !>((snag 2 anchored)))
    (expect-eq !>([id 0 1 'q']) !>((snag 3 anchored)))
    (expect-eq !>([twice 4 7 'abc']) !>((snag 4 anchored)))
    (expect-eq !>([twice 0 3 'abc']) !>((snag 5 anchored)))
  ==
++  test-complete-snapshot-fits
  ^-  tang
  =/  locator  (crip (reap 1.024 'x'))
  =/  saved  (publish-snapshot:ev ~zod fixed-now source 'é' %full locator ~ %note *evidence-state)
  =/  id  (need snapshot.source.saved)
  =/  roomy  (snapshot-projection:ev id 0 2 8.192 store.saved)
  =/  limit  (met 3 (en:json:html roomy))
  =/  exact  (snapshot-projection:ev id 0 2 limit store.saved)
  =/  short  (snapshot-projection:ev id 0 2 (dec limit) store.saved)
  ;:  weld
    (expect-eq !>([%s 'ok']) !>((field exact 'status')))
    (expect-eq !>([%s 'é']) !>((field exact 'text')))
    (expect-eq !>(limit) !>((met 3 (en:json:html exact))))
    (expect-eq !>([%s 'budget-exhausted']) !>((field short 'status')))
  ==
::  Failed admission must preserve every old snapshot and body reference.
++  test-snapshot-admission-and-bounded-expansion
  =/  first  published
  =/  malformed  (@t 0xc3)
  =/  rejected
    (publish-snapshot:ev ~zod fixed-now source.first malformed %full '' ~ %note store.first)
  ::  The limit counts available snapshots, not the lifetime counter.
  =/  capped
    =/  template  (~(got by snapshots.store.first) (need snapshot.source.first))
    =/  filler=(map @ux evidence-snapshot)
      =/  n=@ud  4.096
      =|  acc=(map @ux evidence-snapshot)
      |-
      ?:  =(0 n)  acc
      $(n (dec n), acc (~(put by acc) `@ux`n template(id `@ux`n)))
    store.first(snapshots (~(uni by snapshots.store.first) filler))
  =/  full
    (publish-snapshot:ev ~zod fixed-now source.first 'new' %full '' ~ %note capped)
  =/  id  (need snapshot.source.first)
  =/  exact  (snapshot-projection:ev id 1 2 2.048 store.first)
  =/  split  (snapshot-projection:ev id 2 1 2.048 store.first)
  =/  small  (snapshot-projection:ev id 0 4 1.024 store.first)
  =/  huge  (bex 4.096)
  =/  bad-start  (snapshot-projection:ev 0x0 huge 1 1.024 store.first)
  =/  bad-length  (snapshot-projection:ev 0x0 0 huge 1.024 store.first)
  ;:  weld
    (expect-eq !>(`%invalid-utf8) !>(error.rejected))
    (expect-eq !>(source.first) !>(source.rejected))
    (expect-eq !>(store.first) !>(store.rejected))
    (expect-eq !>(`%snapshot-limit) !>(error.full))
    (expect-eq !>(capped) !>(store.full))
    (expect-eq !>([%s 'é']) !>((field exact 'text')))
    (expect-eq !>([%s 'invalid']) !>((field split 'status')))
    (expect-eq !>([%s 'invalid']) !>((field bad-start 'status')))
    (expect-eq !>([%s 'invalid']) !>((field bad-length 'status')))
    (expect-eq !>(%.y) !>((lte (met 3 (en:json:html small)) 1.024)))
  ==
--
