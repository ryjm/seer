/-  *seer, mcp
/+  *test, seer, api=seer-mcp, reads=seer-read
|%
+$  arguments  (map @t argument:tool:mcp)
::
++  envelope-args
  ^-  arguments
  %-  my
  :~  ['idempotency_epoch' %string (scot %da ~2026.9.2)]
      ['operation_id' %string 'draft']
  ==
::
++  test-mcp-mutation-envelope-validation
  ^-  tang
  =/  args  envelope-args
  =/  bad
    |=  [key=@t value=argument:tool:mcp]
    (mutation-envelope:api (~(put by args) key value))
  =/  long=@t  (lsh 3^128 'a')
  =/  alternate  '~2026.9.2..00.00.00'
  ;:  weld
    (expect-eq !>(`[~2026.9.2 'draft']) !>((mutation-envelope:api args)))
    (expect-eq !>(~) !>((mutation-envelope:api (~(del by args) 'idempotency_epoch'))))
    (expect-eq !>(~) !>((bad 'idempotency_epoch' %number 1)))
    (expect-eq !>(~) !>((bad 'idempotency_epoch' %string '')))
    (expect-eq !>(~) !>((bad 'idempotency_epoch' %string long)))
    (expect-eq !>(~) !>((bad 'idempotency_epoch' %string 'bad-date')))
    (expect-eq !>(`~2026.9.2) !>((slaw %da alternate)))
    (expect-eq !>(~) !>((bad 'idempotency_epoch' %string alternate)))
    (expect-eq !>(~) !>((mutation-envelope:api (~(del by args) 'operation_id'))))
    (expect-eq !>(~) !>((bad 'operation_id' %boolean %.n)))
    (expect-eq !>(~) !>((bad 'operation_id' %string '')))
    (expect-eq !>(~) !>((bad 'operation_id' %string long)))
    (expect-eq !>(~) !>((bad 'operation_id' %string `@t`0xff)))
    (expect-eq !>([%ok ~]) !>((mutation-model:api args)))
    (expect-eq !>([%ok `%first]) !>((mutation-model:api (~(put by args) 'model_id' [%string 'first']))))
    (expect-eq !>(%invalid) !>((mutation-model:api (~(put by args) 'model_id' [%number 1]))))
  ==
::
++  test-mcp-optional-arg-type-checks
  ^-  tang
  =/  stack=arguments
    (my ~[['scope_type' %string 'stack'] ['scope_id' %string 's1']])
  =/  learn
    (~(gas by stack) ~[['objective' %string 'Learn'] ['provider' %string 'codex']])
  =/  note
    (~(gas by stack) ~[['context_id' %string 'n1'] ['kind' %string 'note'] ['label' %string 'Source']])
  =/  wrong
    |=  [args=arguments key=@t]
    (~(put by args) key [%boolean %.n])
  =/  inspect
    |=  [kind=@tas args=arguments]
    (mole |.((inspection-path:api kind ~zod args)))
  =/  attach
    |=  args=arguments
    (mole |.((mutation-action:api %add-context-source ~zod args ~)))
  =/  scope
    |=  args=arguments
    (mole |.((scope-arg:api ~zod args)))
  =/  read
    |=  args=arguments
    -:(read-query:api 'seer/list-context-sources' %context (default-read-owner:api ~zod args))
  =/  oversized
    |=  [key=@t limit=@ud]
    (inspect %learning (~(put by learn) key [%string `@t`(lsh 3^limit 'x')]))
  ;:  weld
    (expect-eq !>(%.y) !>(?=(^ (inspect %receipt envelope-args))))
    (expect-eq !>(~) !>((inspect %receipt (wrong envelope-args 'payload_digest'))))
    (expect-eq !>(%.y) !>(?=(^ (inspect %learning learn))))
    (expect-eq !>(~) !>((inspect %learning (wrong learn 'title'))))
    (expect-eq !>(~) !>((inspect %learning (wrong learn 'front'))))
    (expect-eq !>(~) !>((inspect %learning (wrong learn 'back'))))
    (expect-eq !>(~) !>((inspect %learning (wrong learn 'snapshot_ref'))))
    (expect-eq !>(~) !>((oversized 'title' 4.096)))
    (expect-eq !>(~) !>((oversized 'front' 65.536)))
    (expect-eq !>(~) !>((oversized 'back' 65.536)))
    (expect-eq !>(`[%stack ~zod %s1 ~]) !>((scope stack)))
    (expect-eq !>(~) !>((scope (wrong stack 'owner'))))
    (expect-eq !>(~) !>((scope (wrong stack 'card_id'))))
    (expect-eq !>(%.y) !>(?=(^ (attach note))))
    (expect-eq !>(~) !>((attach (wrong note 'locator'))))
    (expect-eq !>(~) !>((attach (wrong note 'content'))))
    (expect-eq !>(%ok) !>((read stack)))
    (expect-eq !>(%error) !>((read (wrong stack 'owner'))))
  ==
::
++  test-mcp-read-query-seeded-property
  ^-  tang
  =/  rng  ~(. og 0x7201)
  =/  tools=(list [name=@t kind=agent-read-kind args=arguments])
    :~  ['seer/list-stacks' %stack ~]
        ['seer/get-stack' %card (my ~[['stack_id' %string 's1']])]
        ['seer/list-captures' %capture (my ~[['capture_id' %string 'job']])]
        ['seer/list-context-sources' %context (my ~[['scope_type' %string 'capture'] ['scope_id' %string 'job']])]
        ['seer/list-context-sources' %context (my ~[['scope_type' %string 'stack'] ['scope_id' %string 's1'] ['owner' %string '~zod']])]
    ==
  =/  edits=(list [valid=? key=@t value=argument:tool:mcp])
    :~  [%.y 'id' %string 'row-1']
        [%.n 'id' %string 'Bad slug']
        [%.n 'id' %boolean %.y]
        [%.n 'unknown' %string 'x']
        [%.n 'limit' %number 20]
        [%.n 'limit' %string '0']
        [%.y 'limit' %string '1']
        [%.y 'limit' %string '100']
        [%.n 'limit' %string '101']
        [%.n 'max_bytes' %string '1023']
        [%.y 'max_bytes' %string '1024']
        [%.y 'max_bytes' %string '262144']
        [%.n 'max_bytes' %string '262145']
        [%.n 'scope_type' %string 'bad']
        [%.n 'scope_id' %boolean %.n]
        [%.n 'owner' %number 0]
    ==
  =/  left  200
  =/  accepted  0
  |-
  ?:  =(0 left)
    (expect-eq !>(%.y) !>(&((gth accepted 0) (lth accepted 200))))
  =^  tool-index  rng  (rads:rng (lent tools))
  =^  edit-index  rng  (rads:rng (lent edits))
  =/  tool  (snag tool-index tools)
  =/  edit  (snag edit-index edits)
  =/  args  (~(put by args.tool) key.edit value.edit)
  =/  result  (read-query:api name.tool kind.tool args)
  ?.  =(valid.edit ?=(%ok -.result))
    (expect-eq !>([tool edit]) !>(result))
  ?:  ?=(%error -.result)
    ?>  !=('' message.result)
    $(left (dec left))
  ?>  ?=(~ (agent-read-error:seer query.result))
  $(left (dec left), accepted +(accepted))
::
++  test-decode-read-seeded-property
  ^-  tang
  =/  large=agent-read  *agent-read
  =.  cursor.large  ``@t`(lsh 3^10.000 'x')
  =/  encoded  (scot %uv (jam large))
  ?>  (gth (met 3 encoded) 16.384)
  ?>  ?=(~ (decode-read:reads encoded))
  =/  rng  ~(. og 0x7202)
  =/  left  200
  |-
  ?:  =(0 left)  ~
  =^  bits  rng  (raws:rng 128)
  =^  variant  rng  (rads:rng 4)
  =/  query=agent-read
    %*  .  *agent-read
      kind        %stack
      projection  %metadata
      limit       +((mod bits 100))
      max-bytes   (add 1.024 (mod bits 261.121))
      id          `(@tas (cat 3 's' (scot %ud (mod bits 1.000))))
    ==
  =/  packed  (jam query)
  =/  raw=@t
    ?+  variant  (scot %uv packed)
      %0  (cat 3 0xff bits)
      %1  (scot %uv (jam [bits ~]))
      %2  (scot %uv (cat 0 packed +(bits)))
    ==
  =/  expected=(unit agent-read)  ?:(=(3 variant) `query ~)
  =/  actual  (decode-read:reads raw)
  ?.  =(expected actual)  (expect-eq !>([raw expected]) !>([raw actual]))
  $(left (dec left))
--
