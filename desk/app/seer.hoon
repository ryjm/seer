/-  seer-types=seer
/+  *server, *seer, *seer-json, *seer-mcp, reader=seer-read, ev=seer-evidence, effects=seer-effects, memory=seer-learning, oa=seer-oauth, net=seer-net, form=seer-form, default-agent, agentio
/=  index  /app/seer/index
/*  seer-tile  %png  /lib/web/seer-tile/png
::  htmx 2.0.2 dist/htmx.min.js, pinned from unpkg;
::  sha256 e1746d9759ec0d43c5c284452333a310bb5fd7285ebac4b2dc9bf44d72b5a887
::
/*  htmx-src  %js  /lib/web/htmx-min/js
::
/*  rwkv-loader-src  %js  /lib/web/rwkv-loader/js
::
=,  seer-types
|%
++  migrate-0-to-1
  |=  old=seer-state-0
  ^-  seer-state-1
  :*  stacks.old
      paths.old
      stack-subs.old
      captures.old
      provenance.old
      questions.old
      models.old
      changes.old
      logins.old
      accounts.old
      catalog-pending.old
      catalog-active.old
      catalog-serial.old
      contexts.old
      context-count.old
      evidence.old
      learning.old
      shared-context.old
      shared-manifest-rev.old
      outstanding-keens.old
      remote-manifests.old
      recent-clay.old
      context-revs.old
      review-log=*revlog
      next-review-id=0
      pending-show=~
      operating.old
  ==
++  migrate-1-to-2
  |=  old=seer-state-1
  ^-  seer-state-2
  :*  stacks.old
      paths.old
      stack-subs.old
      captures.old
      provenance.old
      questions.old
      models.old
      changes.old
      logins.old
      accounts.old
      catalog-pending.old
      catalog-active.old
      catalog-serial.old
      contexts.old
      context-count.old
      evidence.old
      learning.old
      shared-context.old
      shared-manifest-rev.old
      outstanding-keens.old
      remote-manifests.old
      recent-clay.old
      context-revs.old
      review-log.old
      next-review-id.old
      pending-show.old
      rwkv=rwkv-default
      predictions=~
      operating.old
  ==
++  migrate-2-to-3
  |=  old=seer-state-2
  ^-  seer-state
  :*  stacks.old
      paths.old
      stack-subs.old
      captures.old
      provenance.old
      questions.old
      models.old
      changes.old
      logins.old
      accounts.old
      catalog-pending.old
      catalog-active.old
      catalog-serial.old
      contexts.old
      context-count.old
      evidence.old
      learning.old
      shared-context.old
      shared-manifest-rev.old
      outstanding-keens.old
      remote-manifests.old
      recent-clay.old
      context-revs.old
      review-log.old
      next-review-id.old
      pending-show.old
      rwkv.old
      predictions.old
      rwkv-blobs=~
      operating.old
  ==
::  A bad escape in the blob name or query must not turn a store
::  request into a login redirect. Parse just the path, allowing a tail.
::
++  rwkv-store-request
  |=  url=@t
  ^-  ?
  =/  parsed  (apat:de-purl:html [[1 1] (trip url)])
  ?~  q.parsed  %.n
  =/  site  q.p.u.q.parsed
  ?.  ?=([%apps %seer %rwkv *] site)  %.n
  ::  Without a fourth segment, check that +apat finished the third.
  ?|(?=(^ t.t.t.site) ?=(?(~ [%'?' *]) q.q.u.q.parsed))
::
::  +rwkv-blob-sha: the sha-256 a store path names, 64 hex digits
::
++  rwkv-blob-sha
  |=  seg=@t
  ^-  (unit @ux)
  (rush seg (bass 16 (stun [64 64] hit)))
::  +rwkv-store-bytes: what all stored blobs hold together
::
++  rwkv-store-bytes
  |=  store=rwkv-store
  ^-  @ud
  (roll ~(val by store) |=([blob=rwkv-blob n=@ud] (add n p.data.blob)))
::  Every stored manifest is a rollback root, even with scheduling off.
::  Older manifests omit the companion hashes, so keep all source and
::  notices for them. If a root cannot be read, collect nothing.
::
++  rwkv-retained
  |=  [store=rwkv-store pin=(unit @ux)]
  ^-  (unit rwkv-store)
  ?:  ?&(?=(^ pin) !(~(has by store) u.pin))  ~
  =/  digest
    |=  hex=@t
    ^-  (unit @ux)
    ?.  =(64 (met 3 hex))  ~
    (rwkv-blob-sha (crip (cass (trip hex))))
  =/  rows  ~(tap by store)
  =/  roots  rows
  =|  keep=(set @ux)
  =/  legacy=?  %.n
  |-  ^-  (unit rwkv-store)
  ?~  roots
    :-  ~
    %-  malt
    %+  skim  rows
    |=  [sha=@ux blob=rwkv-blob]
    ?:  (~(has in keep) sha)  %.y
    ?&(legacy !?=(?(%'application/wasm' %'application/octet-stream') type.blob))
  =/  [sha=@ux blob=rwkv-blob]  i.roots
  ?.  ?|(=(`sha pin) =(%'application/json' type.blob))  $(roots t.roots)
  =/  manifest  (decode:net q.data.blob)
  ?~  manifest  ~
  =/  binary
    |=  key=@t
    ^-  (unit @ux)
    =/  entry  (get:net u.manifest key)
    ?~  entry  ~
    (biff (get-string:net u.entry 'sha256') digest)
  =/  engine  (binary 'engine')
  =/  weights  (binary 'weights')
  ?~  engine  ~
  ?~  weights  ~
  =.  keep  (~(gas in keep) ~[sha u.engine u.weights])
  =/  files  (get:net u.manifest 'files')
  ?~  files  $(roots t.roots, legacy %.y)
  =/  names=(list @t)
    ~['LICENSE' 'NOTICE' 'THIRD-PARTY-LICENSES' 'rwkv-engine-source.tar' 'WEIGHTS-NOTICE.md']
  =/  hashes
    %+  murn  names
    |=  name=@t
    (biff (get-string:net u.files name) digest)
  ?.  =((lent hashes) (lent names))  ~
  $(roots t.roots, keep (~(gas in keep) hashes))
::
::  +in-unit-interval: a probability. nan fails both comparisons.
::
++  in-unit-interval
  |=  p=@rd
  ^-  ?
  &((gte:rd p .~0) (lte:rd p .~1))
::
::  +rwkv-queue: due cards from fresh predictions, capped at max-daily:
::  cards with r below target, ascending r; then sm-2 due cards with no
::  prediction, in sm-2 order; then, while short of min-daily, the
::  lowest-r cards left. cards with equal r keep their .cards order.
::
++  rwkv-queue
  |=  [cfg=rwkv-config r=(map card-key @rd) cards=(list review) sm2=(list review)]
  ^-  (list review)
  ?:  =(0 max-daily.cfg)  ~
  ::  +sort pivots on a list's first element, so a run of equal scores,
  ::  as a collapsed model gives every card, costs it a pass per card.
  ::  partition distinct scores instead, keeping each run in .cards
  ::  order. -0 and 0 are equal scores with different bits, so they
  ::  share one run.
  ::
  =/  runs=(map @rd (list review))
    %+  roll  (flop cards)
    |=  [rev=review runs=(map @rd (list review))]
    =/  p  (~(get by r) `card-key`[who.rev stack.rev item.rev])
    ?~  p  runs
    =/  k=@rd  ?:(=(.~-0 u.p) .~0 u.p)
    (~(put by runs) k [rev (~(gut by runs) k ~)])
  ::  Take the lowest .limit cards. Like +sort, partition around the
  ::  first score, but never sort a higher partition we won't reach.
  ::
  =/  lowest
    |=  [limit=@ud rows=(list [score=@rd run=(list review)])]
    ^-  (list review)
    ?~  rows  ~
    =/  sides  (skid t.rows |=([p=@rd *] (lth:rd p score.i.rows)))
    =/  lower  $(rows p.sides)
    =/  left  (sub limit (lent lower))
    ?:  =(0 left)  lower
    =/  size  (lent run.i.rows)
    %+  weld  lower
    ?:  (gte size left)  (scag left run.i.rows)
    (weld run.i.rows $(rows q.sides, limit (sub left size)))
  =/  groups  (skid ~(tap by runs) |=([p=@rd *] (lth:rd p target.cfg)))
  =/  predicted  (lowest max-daily.cfg p.groups)
  ?:  =(max-daily.cfg (lent predicted))  predicted
  =/  due=(list review)
    %+  weld  predicted
    (skip sm2 |=(rev=review (~(has by r) `card-key`[who.rev stack.rev item.rev])))
  =/  count  (lent due)
  %+  scag  max-daily.cfg
  ?:  (gte count min-daily.cfg)  due
  (weld due (lowest (sub min-daily.cfg count) q.groups))
::  +from-eyre: whether Eyre carries the request .eyre-id.
::
::    Gall keeps a deal's provenance only when the deal names this ship
::    as its source. Eyre deals as the request's identity, so a guest's
::    or an eauth visitor's poke and watch arrive with an empty sap, as a
::    deal over Ames does. Such a request is Eyre's when Eyre is
::    watching its response as that identity: Gall records the watch in
::    .sup, under the duct Eyre opened, before it runs +on-watch, and
::    Eyre watches before it pokes.
::
++  from-eyre
  |=  [bol=bowl:gall eyre-id=@ta]
  ^-  ?
  ?:  =(our.bol src.bol)  =(/eyre sap.bol)
  ::  A channel subscription also comes from Eyre. Only the response
  ::  wire may watch this path, even while that wire is already present.
  =/  matches=(list [=duct =ship =path])
    %+  skim  ~(tap by sup.bol)
    |=  [=duct =ship =path]
    ?&(=(src.bol ship) =(/http-response/[eyre-id] path))
  ?~  matches  %.n
  ?&  ?=(~ t.matches)
      ?=(^ duct.i.matches)
      =(i.duct.i.matches /eyre/watch-response/[eyre-id])
  ==
+$  card  card:agent:gall
::
--
::
::  A save with incomplete pending scopes keeps the full scans until reload.
=/  scan-provider-history=?  %.n
=|  seer-state
=*  state  -
^-  agent:gall
=<
  |_  bol=bowl:gall
  +*  this       .
      seer-core  +>
      io         ~(. agentio bol)
      sc         ~(. seer-core bol)
      def        ~(. (default-agent this %|) bol)
  ::
  ++  on-init
    ^-  (quip card _this)
    :_  this(epoch.operating.state now.bol, rwkv.state rwkv-default)
    :~
      [%pass /bind/seer %arvo %e %connect [~ /seer] dap.bol]
      [%pass /bind/seer %arvo %e %connect [~ /apps/seer] dap.bol]
    ==
  ::
  ++  on-poke
    |=  [=mark =vase]
    ^-  (quip card _this)
    ::  All poke ingress is local. Federation uses watches/facts.
    ::  eyre attributes unauthenticated requests to an anonymous identity,
    ::  so the owner check exempts the http request that redirects to login.
    ~|  'seer-owner-action-required'
    ?>  ?|(=(our.bol src.bol) =(%handle-http-request mark))
    ::  older prediction commands could omit the artifact. reject
    ::  those before the hard cast or any pending dispatch.
    =/  batch  ?&(=(%seer-action mark) ?=([@ @ @ @ @ %rwkv-predictions *] q.vase))
    =/  decoded  ?:(batch ((soft command) q.vase) ~)
    ?:  ?&(batch ?=(~ decoded))  [~ this]
    =/  prior  state
    =^  cards  state
      ?+    mark  (on-poke:def mark vase)
          %noun
        =/  native  sc
        =.  operator-authorized.native  trusted-operator:native
        (poke-noun:native !<(* vase))
          %seer-action
        =/  envelope  ?~(decoded !<(command vase) u.decoded)
        =/  native  sc
        =.  operator-authorized.native  trusted-operator:native
        (apply-command:native envelope)
          %handle-http-request
        ::  only Eyre, the local vane, carries an HTTP request: a local
        ::  agent or another ship poking this mark is refused, so none can
        ::  stand in for Eyre or answer a live request. Eyre pokes
        ::  authenticated requests as this ship; a guest identity only ever
        ::  receives the redirect, or a 403 from the rwkv store, whose
        ::  clients are fetch and curl.
        =+  !<([eyre-id=@ta =inbound-request:eyre] vase)
        ?>  (from-eyre bol eyre-id)
        ?:  ?&(authenticated.inbound-request =(our.bol src.bol))
          %+  poke-handle-http-request:sc  eyre-id
          inbound-request
        :_  state
        %+  give-simple-payload:app  eyre-id
        ?:  (rwkv-store-request url.request.inbound-request)
          [[403 ~] ~]
        ::  Eyre reads the whole return URL from one query field.
        =/  target  (crip (en-urlt:html (trip url.request.inbound-request)))
        (login-redirect:gen request.inbound-request(url target))
      ==
    =^  more  state  (flush:sc prior)
    [(weld cards more) this]
  ::
  ++  on-watch
    |=  =path
    ^-  (quip card _this)
    =^  cards  state
      ?+  path  (on-watch:def path)
        ::  local feeds: /seer-primary carries every library delta and
        ::  /seertile the due count, so no other ship may watch them
        [%seertile ~]                ?>(=(our.bol src.bol) peer-seertile:sc)
        [%seer-primary ~]            ?>(=(our.bol src.bol) [~ state])
        ::  Eyre watches for its response as the request's identity, a
        ::  guest's included; no other watcher may read a response
        [%http-response @ ~]         ?>((from-eyre bol i.t.path) [~ state])
        [%stack @ ~]                 (peer-stack:sc i.t.path)
        [%shared-context ~]          serve-shared-manifest:sc
        [%shared-context %file @ *]  (serve-shared-file:sc t.t.path)
      ==
    [cards this]
  ::
  ++  on-agent
    |=  [=wire =sign:agent:gall]
    ^-  (quip card _this)
    =.  operating.state  operating.state(changed ~, failure ~)
    ?:  ?=([%seer-toil ?(%question %change) @ @ ~] wire)
      ?.  =(our.bol src.bol)  [~ this]
      =/  prior  state
      =^  cards  state  (take-toil:sc i.t.wire i.t.t.wire i.t.t.t.wire sign)
      =.  operating.state  operating.state(changed ~, failure ~)
      =^  more  state  (flush:sc prior)
      [(weld cards more) this]
    =/  current-fetch
      ?.  ?=([%shared-fetch @ @ ~] wire)  %.y
      =/  source  (~(get by contexts.state) i.t.wire)
      ?~  source  %.n
      =(generation.u.source (slav %ud i.t.t.wire))
    ?.  current-fetch  [~ this]
    =/  before  observation-view:sc
    =^  moves  this
      ^-  (quip card _this)
      ?+    -.sign  (on-agent:def wire sign)
          %watch-ack
        ?:  ?=([%shared-manifest @ ~] wire)
          ?~  p.sign  [~ this]
          =^  cards  state
            (fail-remote-manifest:sc (slav %p i.t.wire))
          [cards this]
        ?:  ?=([%import @ @ ~] wire)
          [~ this]
        ?.  ?=([%shared-fetch @ @ ~] wire)
          (on-agent:def wire sign)
        ?~  p.sign  [~ this]
        =^  cards  state
          %+  fail-shared-fetch:sc  i.t.wire
          'That ship shares nothing at this path.'
        [cards this]
          %kick
        ?:  ?=([%shared-fetch @ @ ~] wire)
          =^  cards  state
            %+  fail-shared-fetch:sc  i.t.wire
            'The ship disconnected before replying.'
          [cards this]
        ?:  ?=([%shared-manifest @ ~] wire)
          =^  cards  state
            (fail-remote-manifest:sc (slav %p i.t.wire))
          [cards this]
        ::  older publishers kick after every snapshot. keep the copy
        ::  until an explicit follow opens another watch.
        [~ this]
          %fact
        ?+    wire  (on-agent:def wire sign)
            [%shared-fetch @ @ ~]
          =^  cards  state
            (take-shared-fetch:sc i.t.wire cage.sign)
          [cards this]
            [%shared-manifest @ ~]
          =^  cards  state
            %+  take-remote-manifest:sc  (slav %p i.t.wire)
            cage.sign
          [cards this]
            [%import @ @ ~]
          =/  name  i.t.t.wire
          ?+  p.cage.sign  ~|([%seer-bad-sub-mark wire p.cage.sign] !!)
              %seer-primary-delta
            =^  cards  state
              %:  apply-remote-delta:sc
                (slav %p i.t.wire)
                name
                !<(primary-delta q.cage.sign)
              ==
            [cards this]
              %seer-stack
            =/  =stack  !<(stack q.cage.sign)
            =^  cards  state
              (handle-import-stack:sc (slav %p i.t.wire) name stack)
            [cards this]
          ==
        ==
      ==
    =/  act=(unit action)
      ?+  wire  ~
        [%shared-fetch @ @ ~]  `[%refresh-context-source i.t.wire]
        [%import @ @ ~]  `[%import (slav %p i.t.wire) i.t.t.wire]
      ==
    ?~  act  [moves this]
    =^  moves  state
      ?.  ?&(?=(%import -.u.act) !=(subscribed.before stack-subs.state))
        [moves state]
      (archive-removed-sources:sc who.u.act stack.u.act subscribed.before moves)
    =.  operating.state
      (track-agent-state our.bol now.bol u.act before observation-view:sc operating.state)
    =?  pending-show.state  ?&(?=(%import -.u.act) !=(~ pending-show.state))
      (retain-shows:sc ~(tap in changed.operating.state))
    =.  operating.state  operating.state(changed ~, failure ~)
    [moves this]
  ::
  ++  on-arvo
    |=  [=wire =sign-arvo]
    ^-  (quip card _this)
    =/  prior  state
    ?:  ?=([%seer-renew-cooldown @ @ ~] wire)
      ?.  ?=([%behn %wake ~] sign-arvo)  [~ this]
      =/  provider  ((soft ai-provider) (slav %tas i.t.wire))
      ?~  provider  [~ this]
      =/  slot  (~(get by accounts.state) u.provider)
      ?~  slot  [~ this]
      ?.  ?&  =(serial.renewal.u.slot (slav %ud i.t.t.wire))
              =(%renew (renewal-state:oa u.slot now.bol))
          ==
        [~ this]
      =^  cards  state  (flush:sc prior)
      [cards this]
    =.  operating.state  operating.state(changed ~, failure ~)
    =/  before  observation-view:sc
    =^  cards  state
      ?+    wire  (on-arvo:def wire sign-arvo)
          [%bind %seer ~]
        [~ state]
          [%eyre ~]
        [~ state]
          [%review-schedule @ @ @ ~]
        (wake:sc wire)
          [%rwkv-expiry @ ~]
        ?.  ?=([%behn %wake ~] sign-arvo)  [~ state]
        (expire-predictions:sc i.t.wire)
          [%shared-timeout @ @ ~]
        =/  source  (~(get by contexts.state) i.t.wire)
        ?~  source  [~ state]
        ?.  =(generation.u.source (slav %ud i.t.t.wire))  [~ state]
        (shared-fetch-timeout:sc i.t.wire generation.u.source)
          [%shared-manifest-timeout @ ~]
        (remote-manifest-timeout:sc (slav %p i.t.wire))
        ::  a wire carries a work or sign-in id as the action named it,
        ::  which need not parse as a symbol (1web, a uuid); read it back
        ::  as it is, so the reply and the deadline still reach the work
        ::
          [?(%seer-request %seer-deadline) ?(%question %change %context) @ @ @ ~]
        =/  key=entity-key  [i.t.wire our.bol %root (@tas i.t.t.wire)]
        =/  job  (~(get by jobs.operating.state) key)
        ?~  job  [~ state]
        ?.  ?&  =(%running execution.u.job)
                =(i.t.t.t.wire (scot %ud attempt.u.job))
                =(i.t.t.t.t.wire (scot %ux (dispatch-token operating.state key attempt.u.job)))
            ==
          [~ state]
        ?:  =(%seer-deadline i.wire)
          ?.  ?=([%behn %wake ~] sign-arvo)  [~ state]
          (take-deadline:sc kind.key id.key attempt.u.job)
        ?.  ?=([%iris %http-response *] sign-arvo)  [~ state]
        (take-response:sc kind.key id.key attempt.u.job client-response.sign-arvo)
          [%seer-request @ @ @ ~]  [~ state]
          [%seer-login @ @ @ ~]
        ?.  ?=([%iris %http-response *] sign-arvo)  [~ state]
        (take-login-response:sc (@tas i.t.wire) (slav %tas i.t.t.wire) (slav %ud i.t.t.t.wire) client-response.sign-arvo)
          [%seer-renew @ @ ~]
        ?.  ?=([%iris %http-response *] sign-arvo)  [~ state]
        =/  provider  ((soft ai-provider) (slav %tas i.t.wire))
        ?~  provider  [~ state]
        (take-renewal:sc u.provider (slav %ud i.t.t.wire) client-response.sign-arvo)
          [%seer-catalog @ @ ~]
        ?.  ?=([%iris %http-response *] sign-arvo)  [~ state]
        =/  provider  ((soft ai-provider) (slav %tas i.t.wire))
        ?~  provider  [~ state]
        (take-catalog:sc u.provider (slav %ud i.t.t.wire) client-response.sign-arvo)
          [%seer-deadline @ @ @ ~]
        ?.  ?&(?=(%login i.t.wire) ?=([%behn %wake ~] sign-arvo))  [~ state]
        (take-deadline:sc %login (@tas i.t.t.wire) (slav %ud i.t.t.t.wire))
          [%seer-poll @ @ ~]
        ?.  ?=([%behn %wake ~] sign-arvo)  [~ state]
        (take-login-poll:sc (@tas i.t.wire) (slav %ud i.t.t.wire))
          [%seer-renew-deadline @ @ ~]
        =/  provider  ((soft ai-provider) (slav %tas i.t.wire))
        ?~  provider  [~ state]
        (take-renewal-deadline:sc u.provider (slav %ud i.t.t.wire))
          [%seer-catalog-deadline @ @ ~]
        =/  provider  ((soft ai-provider) (slav %tas i.t.wire))
        ?~  provider  [~ state]
        (take-catalog-deadline:sc u.provider (slav %ud i.t.t.wire))
      ==
    =/  act=(unit action)
      ?+  wire  ~
        [%review-schedule @ @ @ ~]  `[%raise-item our.bol i.t.wire i.t.t.wire]
        [%shared-timeout @ @ ~]  `[%refresh-context-source i.t.wire]
      ==
    =?  operating.state  ?=(^ act)
      (track-agent-state our.bol now.bol u.act before observation-view:sc operating.state)
    =.  operating.state  operating.state(changed ~, failure ~)
    =^  more  state  (flush:sc prior)
    [(weld cards more) this]
  ::
  ++  on-save  !>([%4 state])
  ++  on-load
    |=  old=vase
    ^-  (quip card _this)
    ::  a bare state's head is the stacks map (a cell or ~), never %1;
    ::  ~ collides with %0, so bare molds are tried before tagged %0
    ::
    =/  new=(unit seer-state)
      ::  %4 widens the generation provider in profiles and jobs only.
      ::  Every %3 noun already fits; no accounts or grants are converted.
      =/  current  ((soft ,[?(%3 %4) seer-state]) q.old)
      ?^  current  `+.u.current
      %+  bind
        ^-  (unit seer-state-2)
        =/  v2  ((soft ,[%2 seer-state-2]) q.old)
        ?^  v2  `+.u.v2
        ::  A configured pin is not proof of which artifact made
        ::  the old batch. Keep the library and let the browser rescore.
        =/  early  ((soft ,[%2 seer-state-2-unpinned]) q.old)
        ?^  early
          =/  prev  +.u.early
          `prev(predictions ~)
        =/  v1  ((soft ,[%1 seer-state-1]) q.old)
        ?^  v1  `(migrate-1-to-2 +.u.v1)
        =/  bare  ((soft seer-state-1) q.old)
        ?^  bare  `(migrate-1-to-2 u.bare)
        =/  bare-0  ((soft seer-state-0) q.old)
        ?^  bare-0  `(migrate-1-to-2 (migrate-0-to-1 u.bare-0))
        =/  v0  ((soft ,[%0 seer-state-0]) q.old)
        ?^  v0  `(migrate-1-to-2 (migrate-0-to-1 +.u.v0))
        ~
      migrate-2-to-3
    ?~  new
      ~|  'seer-state: unrecognized saved state; nuke %seer only as last resort'
      !!
    =.  state  u.new
    =.  scan-provider-history  unindexed-provider-work:sc
    ::  Older saves can still have a first show for a tombstoned card.
    =.  pending-show.state
      %-  ~(rep by pending-show.state)
      |=  [[key=card-key *] keep=_pending-show.state]
      =/  version  (~(get by versions.operating.state) [%card owner.key stack.key item.key])
      ?.  ?&(?=(^ version) !present.u.version)  keep
      (~(del by keep) key)
    =^  expiry  state
      =/  pred  predictions.state
      ?~  pred  [~ state]
      =/  at  computed-at.u.pred
      ?:  (lth now.bol (add at rwkv-max-age))
        [~[(prediction-wait:sc at)] state]
      (expire-predictions:sc (scot %da at))
    =^  overdue  state  settle-overdue:sc
    =^  reviews  state  requeue-overdue-reviews:sc
    ::  As on a normal wake, the event ends after tracking its changes.
    =.  operating.state  operating.state(changed ~, failure ~)
    =^  cards  state  (flush:sc *seer-state)
    ::  Gall retains watches across upgrades. Remove pre-guard listeners
    ::  before even the expiry facts above, once per ship and feed.
    =/  stale=(set [ship path])
      %-  ~(rep by sup.bol)
      |=  [[* who=ship feed=path] seen=(set [ship path])]
      ?:  =(who our.bol)  seen
      ?.  ?=([?(%seer-primary %seertile) ~] feed)  seen
      (~(put in seen) [who feed])
    =/  kicks
      %+  turn  ~(tap in stale)
      |=  [who=ship feed=path]
      (kick-only:io who ~[feed])
    [:(weld kicks -:on-init expiry overdue reviews cards) this]
  ++  on-leave  on-leave:def
  ++  on-peek
    |=  =path
    ^-  (unit (unit cage))
    ?+    path  (on-peek:def path)
        [%x %idempotency-epoch ~]
      ``noun+!>(epoch.operating.state)
        [%x %assistant-model @ ~]
      ``noun+!>((~(get by models.state) (@tas i.t.t.path)))
        [%x %accounts ~]
      ``noun+!>(account-views:sc)
        [%x %operation-result @ ~]
      =/  result  (operation-result:sc i.t.t.path)
      ``json+!>(result)
        [%x %preview-change @ @ ~]
      =/  preview  (change-preview:sc (@tas i.t.t.path))
      ``json+!>((preview-json:effects preview (slav %ud i.t.t.t.path)))
        [%x %preview-proposal @ @ @ ~]
      =/  session  (~(get by captures.state) (@tas i.t.t.path))
      =/  draft=(unit proposal)
        ?~  session  ~
        (~(get by proposals.u.session) (@tas i.t.t.t.path))
      =/  preview=plan-preview
        ?~  draft  [%invalid %not-found 0x0 stacks.state ~ ~]
        (proposal-preview:effects our.bol now.bol stacks.state versions.operating.state u.draft evidence.state learning.state)
      ``json+!>((preview-json:effects preview (slav %ud i.t.t.t.t.path)))
        [%x %learning @ ~]
      ::  Bound the whole encoded %uv segment to 4 KiB before parsing.
      ?:  (gth (met 3 i.t.t.path) 4.096)
        ``json+!>((error-json 'invalid-query' 'learning'))
      =/  query
        %-  mole
        |.
        =/  packed  (slav %uv i.t.t.path)
        =/  value  (need ((soft ,[context-scope @t ai-provider @ud @ud [@t @t @t] (unit @ux)]) (cue packed)))
        ?>  =(packed (jam value))
        value
      =/  result=json
        ?~  query  (error-json 'invalid-query' 'learning')
        =/  [scope=context-scope objective=@t provider=ai-provider limit=@ud max-bytes=@ud content=[@t @t @t] snapshot=(unit @ux)]  u.query
        (lookup-artifacts:memory scope objective provider limit max-bytes content snapshot contexts.state evidence.state versions.operating.state learning.state)
      ``json+!>(result)
        [%x %agent-context ~]
      ``json+!>((read-page:sc `orientation-query:sc))
        [%x %agent-read @ ~]
      ``json+!>((read-page:sc (decode-read:reader i.t.t.path)))
        [%x ?(%entity-version %work) @ @ @ @ ~]
      =/  key=entity-key
        %-  need
        %-  (soft entity-key)
        [(slav %tas i.t.t.path) (slav %p i.t.t.t.path) (@tas i.t.t.t.t.path) (@tas i.t.t.t.t.t.path)]
      ?:  =(%entity-version i.t.path)
        ``noun+!>((~(get by versions.operating.state) key))
      ``noun+!>((~(get by jobs.operating.state) key))
        [%x %context-source @ ~]
      ``noun+!>((~(get by contexts.state) (@tas i.t.t.path)))
        [%x %context-packet @ @ ~]
      =/  id  (slav %ux i.t.t.path)
      =/  max-bytes  (slav %ud i.t.t.t.path)
      =/  packet  (~(get by packets.evidence.state) id)
      =/  result=json
        ?~  packet  (error-json 'not-found' 'context packet')
        (packet-projection:ev u.packet contexts.state evidence.state max-bytes)
      ``json+!>(result)
        [%x %evidence-snapshot @ @ @ @ ~]
      =/  id  (slav %ux i.t.t.path)
      =/  start  (slav %ud i.t.t.t.path)
      =/  length  (slav %ud i.t.t.t.t.path)
      =/  max-bytes  (slav %ud i.t.t.t.t.t.path)
      ``json+!>((snapshot-projection:ev id start length max-bytes evidence.state))
        [%x %mcp %tools ~]
      ``noun+!>(tools)
        [%x %mcp %prompts ~]
      ``noun+!>(prompts)
        [%x %review ~]
      ``noun+!>(all-reviews:sc)
        [%x %revlog ~]
      ``noun+!>((tap:revlog-on review-log.state))
        [%x %rwkv ~]
      ``json+!>((rwkv-json:sc ~))
      ::  a page that holds the revlog's first answers: how many, and the
      ::  head it got with them, in plain digits as a browser writes them.
      ::  anything else reads as a page that holds nothing
      ::
        [%x %rwkv @ @ ~]
      ``json+!>((rwkv-json:sc (both (rush i.t.t.path dem) (rush i.t.t.t.path dem))))
        [%x %all ~]
      ``noun+!>(stacks.state)
        [%x %ai-state ~]
      ``noun+!>(ai-data:sc)
        [%x %logins ~]
      ``noun+!>(redacted-logins:sc)
        [%x %stack-subs ~]
      ``noun+!>(stack-subs.state)
        [%x %stacks *]
      ?~  t.t.path
        ~
      ``noun+!>((~(get by stacks.state) `@tas`i.t.t.path))
    ==
  ++  on-fail   on-fail:def
  --
::  cards: list of outgoing moves
::  form-fence: the precondition or query time cited by a form
::  htmx-request: whether htmx sent the web request being answered
::
=|  $:  cards=(list card)
        system-authorized=$~(%.n ?)
        operator-authorized=$~(%.n ?)
        login-exchange=(unit [id=@tas attempt=@ud])
        form-fields=(map @t @t)
        form-fence=(unit @)
        htmx-request=$~(%.n ?)
        fragment=(unit stack-fragment:index)
    ==
::
|_  bol=bowl:gall
::
++  this  .
::
++  ai-data
  ^-  ai-state
  :*  stacks.state
      captures.state
      provenance.state
      questions.state
      models.state
      changes.state
      contexts.state
      evidence.state
      learning.state
  ==
::
++  observation-view
  ^-  agent-view
  [ai-data stack-subs.state logins.state account-views]
::
++  account-views
  ^-  (map ai-provider account-view)
  %-  ~(run by accounts.state)
  |=(account=provider-account (view-of-account:oa account))
::
++  redacted-logins
  ^-  (map @tas login-request)
  (~(run by logins.state) public-login)
::
++  public-login
  |=  req=login-request
  ^-  login-request
  req(pasted-code '', device-id '', verifier '', nonce '')
::
++  orientation-query
  %*  .  *agent-read
    kind        %orientation
    projection  %metadata
    limit       20
    max-bytes   32.768
  ==
::
++  read-page
  |=  query=(unit agent-read)
  ^-  json
  =/  request  ?~(query orientation-query u.query)
  =/  reviews=(list review)
    ?.  ?=(?(%orientation %stack %card) kind.request)  ~
    all-reviews
  =/  read-core
    (agent-reader:reader our.bol now.bol observation-view operating.state request reviews)
  ?~  query  (error:read-core 'invalid-query')
  page.read-core
::
++  emit
  |=  car=card
  this(cards [car cards])
::
::  Reset only the schedule. +copy-stack sets the item author separately.
::
++  shared-item
  |=  =item
  item(learn (learn [.2.5 0 0]), last-review ~)
::
++  item-names-match
  |=  rows=items
  ^-  ?
  (levy ~(tap by rows) |=([id=@tas row=item] =(id name.row)))
::
++  shared-stack
  |=  =stack
  stack(items (~(run by items.stack) shared-item), review-items ~)
::
++  emit-local
  |=  del=primary-delta
  (emit [%give %fact ~[/seer-primary] %seer-primary-delta !>(del)])
::  A path fact reaches every watcher, including those from before
::  reload. Only /seer-primary can carry the owner's full deltas.
::
++  emit-primary
  |=  del=primary-delta
  =.  ..emit  (emit-local del)
  ?.  ?=(?(%add-item %delete-item %update-stack %delete-stack) -.del)  this
  ?.  =(our.bol who.del)  this
  =/  name
    ?-  -.del
      %add-item      stack.del
      %delete-item   stack.del
      %update-stack  name.data.del
      %delete-stack  stack.del
    ==
  =/  feed=path  /stack/[name]
  ?.  (~(any by sup.bol) |=([=ship =path] =(feed path)))  this
  =/  public=primary-delta
    ?-  -.del
      %add-item      del(data (shared-item data.del))
      %delete-item   del
      %update-stack  del(data (shared-stack data.del))
      %delete-stack  del
    ==
  =/  event=cage  [%seer-primary-delta !>(public)]
  ::  A new stack can reuse the name, not the old stack's subscribers.
  ?:  ?=(%delete-stack -.del)
    (emil (~(fact-kick agentio bol) feed event))
  (emit [%give %fact ~[feed] event])
::
++  emil
  |=  rac=(list card)
  |-  ^+  this
  ?~  rac
    this
  =.  cards  [i.rac cards]
  $(rac t.rac)
::
++  abet
  ^-  (quip card _state)
  [(flop cards) state]
::  +stack-emit: handles state updates for the given stack
::
++  stack-emit
  ::  the door shares one stack across its action arms.
  ::
  |_  =stack
  ::
  ++  add-stack
    ^+  this
    ?.  (~(has by stacks) name.stack)
      %.  [%add-stack our.bol stack]
      %=  emit-primary
        stacks  (~(put by stacks.state) name.stack stack)
      ==
    =/  old-stack  (~(got by stacks) name.stack)
    %~  update-stack  stack-emit
    %=  stack
      items  (~(uni by items.old-stack) items.stack)
    ==
  ::
  ++  add-stack-subs
    ^+  this
    ?>  ?=(%.y -.info.stack)
    =/  info=stack-info  p.info.stack
    =/  key  [owner.info name.stack]
    =/  old  (~(get by stack-subs) key)
    ::  Following again after a kick replaces our copy only if it changed.
    ?:  =(`stack old)  this
    %.  ?~(old [%add-stack owner.info stack] [%update-stack owner.info stack])
    %=  emit-primary
      stack-subs  (~(put by stack-subs.state) key stack)
    ==
  ::
  ++  delete-stack
    |=  owner=@p
    ^+  this
    =?  ..emit  !=(our.bol owner)
      %-  emit
      :*  %pass
          /import/(scot %p owner)/[name.stack]
          %agent
          [owner %seer]
          %leave
          ~
      ==
    =.  ..emit
      %.  [%delete-stack owner name.stack]
      %=    emit-primary
          stacks
        ?:(=(our.bol owner) (~(del by stacks) name.stack) stacks)
          stack-subs
        (~(del by stack-subs) [owner name.stack])
      ==
    update-review
  ::
  ++  update-stack  (save-stack %.y)
  ::  Answers and timer wakes are private even in their timing.
  ::
  ++  save-stack
    |=  publish=?
    ^+  this
    ?.  (~(has by stacks) name.stack)  this
    =.  stacks.state  (~(put by stacks) name.stack stack)
    (?:(publish emit-primary emit-local) [%update-stack our.bol stack])
  ::
  ++  queue-items
    |=  due=items
    ^+  this
    ?:  =(due review-items.stack)  this
    =.  ..emit  (~(save-stack stack-emit stack(review-items due)) %.n)
    update-review
  ::
  ++  delete-item
    |=  item=@tas
    ^+  this
    =.  ..emit
      (emit-primary [%delete-item our.bol name.stack item])
    =.  ..emit
    %~  update-stack  stack-emit
    %=  stack
      items  (~(del by items.stack) item)
      review-items  (~(del by review-items.stack) item)
    ==
    update-review
  ::
  ++  add-item
    |=  =item
    ^+  this
    =.  ..emit
      (emit-primary [%add-item our.bol name.stack item])
    =.  items.stack  (~(uni by items.stack) (my ~[[name.item item]]))
    =.  ..emit  update-stack
    (add-review-item item)
  ::
  ++  edit-item
    |=  =item
    ^+  this
    %~  update-stack  stack-emit
    %=  stack
      items  (~(uni by items.stack) (my ~[[name.item item]]))
      review-items
        ?:  (~(has by review-items.stack) name.item)
          (~(put by review-items.stack) name.item item)
        review-items.stack
    ==
  ::
  ++  add-review-item
    |=  =item
    ^+  this
    (queue-items (~(put by review-items.stack) name.item item))
  ::
  ++  update-learn
    |=  [=item =recall-grade]
    ^+  this
    =/  =learn  (generate-learn item recall-grade)
    =/  review-date=@da  (add now.bol interval.learn)
    =/  =path
      :~  %review-schedule
        (scot %tas name.stack)
        (scot %tas name.item)
        (scot %da review-date)
      ==
    =/  schedule-card=card
      :*  %pass
          path
          [%arvo %b %wait review-date]
      ==
    =/  graded  item(learn learn, last-review `now.bol)
    ::  Save the grade and dequeue together. The queue also depends on
    ::  the new last-review through the live RWKV replay.
    ::
    =.  ..emit
      %.  %.n
      %~  save-stack  stack-emit
      %=  stack
        items         (~(put by items.stack) name.item graded)
        review-items  (~(del by review-items.stack) name.item)
      ==
    =.  ..emit  update-review
    (emit schedule-card)
  ::
  ++  copy-stack
    |=  keep-learned=?
    ^+  this
    ?>  ?=(%.y -.info.stack)
    =/  =stack-info  +.info.stack
    =/  local  (~(get by stacks) name.stack)
    ::  a redacted snapshot has no learning history to replace ours
    ::
    =/  redacted
      ?&  keep-learned
          ?=(^ local)
          =(~ review-items.stack)
          (~(all by items.stack) |=(=item =(item (shared-item item))))
      ==
    =/  take-learning  ?&(keep-learned !redacted)
    =/  copied=items
      %-  ~(urn by items.stack)
      |=  [id=@tas =item]
      =.  author.content.item  our.bol
      ?:  take-learning  item
      =/  old  ?~(local ~ (~(get by items.u.local) id))
      ?~  old  (shared-item item)
      item(learn learn.u.old, last-review last-review.u.old)
    ::  keep the chosen queue membership, but take each slot's owner,
    ::  text and schedule from the merged local cards. drop orphan slots.
    ::
    =/  selected=items
      ?~  local  review-items.stack
      ?:  take-learning
        (~(uni by (~(dif by review-items.u.local) items.stack)) review-items.stack)
      (~(uni by (~(dif by review-items.stack) items.u.local)) review-items.u.local)
    =/  reviews=items
      %-  ~(rep by selected)
      |=  [[id=@tas *] due=items]
      =/  row  (~(get by copied) id)
      ?^  row  (~(put by due) id u.row)
      ::  a publisher's stray slot cannot queue a local-only card
      ::
      ?~  local  due
      =/  slot  (~(get by review-items.u.local) id)
      ?~  slot  due
      ?.  =([our.bol id] [author.content.u.slot name.u.slot])  due
      =/  old  (~(get by items.u.local) id)
      ?~  old  due
      ?.  =([our.bol id] [author.content.u.old name.u.old])  due
      (~(put by due) id u.old)
    %~  add-stack  stack-emit
    %=  stack
      items         copied
      review-items  reviews
      info          [%.y stack-info(owner our.bol)]
    ==
  --
::
++  update-review
  ^+  this
  =/  reviews  all-reviews
  =/  del  [%update-review (silt reviews)]
  %-  emil
  :~  [%give %fact ~[/seer-primary] %seer-primary-delta !>(del)]
      [%give %fact ~[/seertile] %json !>((make-tile-json reviews))]
  ==
::
++  poke-handle-http-request
  |=  [eyre-id=@ta =inbound-request:eyre]
  ^-  (quip card _state)
  ::  +crip drops decoded NULs even inside a path or field. Check the
  ::  encoded bytes before dispatch so distinct inputs cannot alias.
  =/  raw-url  (trip url.request.inbound-request)
  =.  htmx-request
    =(`'true' (get-header:http 'hx-request' header-list.request.inbound-request))
  =/  =request-line
    (fall (rust raw-url ;~(plug apat:de-purl:html yque:de-purl:html)) *request-line)
  =/  has-nul
    |=  raw=tape
    |(?=(^ (find "%00" raw)) (lien raw |=(c=@ =(0 c))))
  ?:  (has-nul raw-url)
    =/  query-start  (find "?" raw-url)
    ?:  ?~(query-start %.y (has-nul (scag u.query-start raw-url)))
      (respond-payload eyre-id (json-status 400 (error-json 'invalid-query' 'path')))
    ?:  ?&  =(%'GET' method.request.inbound-request)
            ::  A raw NUL can prevent the query parser from returning a path.
            ?|  ?=([[~ [%apps %seer %operation-result ~]] ^] request-line)
                =(`0 (find "/apps/seer/operation-result?" raw-url))
            ==
        ==
      (respond-payload eyre-id invalid-operation-query)
    (respond-payload eyre-id not-found:gen)
  ?+  method.request.inbound-request
    (respond-payload eyre-id [[405 ~] ~])
  ::
      %'GET'
    =/  result=(each (quip card _state) tang)
      (mule |.((web-get eyre-id request-line)))
    ?:  ?=(%| -.result)
      %-  (slog leaf+"seer: page failed {raw-url}" p.result)
      (respond-payload eyre-id [[500 ['content-type' 'text/plain']~] `(as-octs:mimes:html 'Seer could not render this page.')])
    p.result
  ::
      %'POST'
    =/  pairs=(list [@t @t])
      =/  body  (fall body.request.inbound-request *octs)
      ::  A form is text. Its atom must represent every declared byte.
      ?.  =(p.body (met 3 q.body))  ~
      ?^  (find "%00" (trip q.body))  ~
      (pairs:form q.body)
    ::  Each selected source and provider has its own checkbox name.
    ::  Reject ambiguous decoded names before choosing any field value.
    =/  names  (turn pairs |=([key=@t *] key))
    ?.  =((lent names) ~(wyt in (silt names)))
      (respond-payload eyre-id (json-status 400 (error-json 'duplicate-field' 'form')))
    =/  fields=(map @t @t)  (malt pairs)
    =/  result=(each (quip card _state) tang)
      (mule |.((web-post(form-fields fields) eyre-id request-line fields)))
    ?:  ?=(%| -.result)
      (respond-page eyre-id [%inbox ~] `'Invalid form. No operation was applied.')
    p.result
  ::
      %'DELETE'
    ?.  ?=([[~ [%apps %seer %rwkv @t ~]] ~] request-line)
      (respond-payload eyre-id [[405 ~] ~])
    =/  seg  i.t.t.t.site.request-line
    ?.  =(%unreferenced seg)
      =/  refuse
        |=  [status=@ud code=@t]
        (respond-payload eyre-id (json-status status (error-json code seg)))
      =/  sha  (rwkv-blob-sha seg)
      ?~  sha  (refuse 400 'invalid-sha256')
      =/  blob  (~(get by rwkv-blobs.state) u.sha)
      ?~  blob  (refuse 404 'not-found')
      ?:  =(sha artifact-hash.rwkv.state)  (refuse 409 'active-manifest')
      ?.  =(%'application/json' type.u.blob)  (refuse 409 'not-a-manifest')
      =.  rwkv-blobs.state  (~(del by rwkv-blobs.state) u.sha)
      (respond-payload eyre-id [[204 ~] ~])
    =/  kept  (rwkv-retained rwkv-blobs.state artifact-hash.rwkv.state)
    ?~  kept
      (respond-payload eyre-id (json-status 409 (error-json 'invalid-manifest' 'rwkv')))
    =.  rwkv-blobs.state  u.kept
    (respond-payload eyre-id [[204 ~] ~])
  ::
      %'PUT'
    ?.  ?=([[~ [%apps %seer %rwkv @t ~]] ~] request-line)
      (respond-payload eyre-id [[405 ~] ~])
    (put-rwkv-blob eyre-id i.t.t.t.site.request-line request.inbound-request)
  ==
::
::  +put-rwkv-blob: store an upload under the sha-256 its path names, if
::  its bytes hash to it, its content-type is a +rwkv-blob-type, and the
::  store stays within +rwkv-store-cap. the same bytes again change
::  nothing.
::
++  put-rwkv-blob
  |=  [eyre-id=@ta seg=@t =request:http]
  ^-  (quip card _state)
  =/  data=octs  (fall body.request [0 0])
  =/  sha  (rwkv-blob-sha seg)
  =/  type
    ((soft rwkv-blob-type) (fall (get-header:http 'content-type' header-list.request) ''))
  =/  refuse
    |=  [status=@ud code=@t]
    (respond-payload eyre-id (json-status status (error-json code seg)))
  ?~  sha  (refuse 400 'invalid-sha256')
  ?~  type  (refuse 415 'unsupported-type')
  ?:  (gth (met 3 q.data) p.data)  (refuse 400 'invalid-body')
  ?.  =(u.sha (rev 3 32 (shay data)))  (refuse 400 'hash-mismatch')
  ?:  (~(has by rwkv-blobs.state) u.sha)
    (respond-payload eyre-id [[204 ~] ~])
  ?:  (gth (add p.data (rwkv-store-bytes rwkv-blobs.state)) rwkv-store-cap)
    (refuse 413 'store-full')
  =.  rwkv-blobs.state  (~(put by rwkv-blobs.state) u.sha [u.type data])
  (respond-payload eyre-id [[201 ~] ~])
::
++  web-get
  |=  [eyre-id=@ta =request-line]
  ^-  (quip card _state)
  ?+  request-line
    (respond-payload eyre-id not-found:gen)
  ::  canonical browser routes.
      [[~ [%apps %seer %activity ~]] *]
    =/  operation  (get-arg args.request-line 'operation-id')
    ?~  operation  (respond-page eyre-id [%activity ~] ~)
    ?.  ?&(!=('' u.operation) (bounded-text:ev u.operation 128))
      (respond-page eyre-id [%activity ~] `'Enter an operation ID of 1 to 128 characters. You can copy one from Activity.')
    =/  epoch
      (slaw %da (fall (get-arg args.request-line 'idempotency-epoch') (scot %da epoch.operating.state)))
    ?~  epoch
      (respond-page eyre-id [%activity ~] `'The history date is not valid. Copy it from the operation details, or open Activity to search current history.')
    =/  expected  (get-arg args.request-line 'digest')
    =.  expected  ?~(expected ~ ?:(=('' u.expected) ~ expected))
    =/  digest=(unit @ux)  ?~(expected ~ (slaw %ux u.expected))
    ?:  ?&(?=(^ expected) ?=(~ digest))
      (respond-page eyre-id [%activity ~] `'The request fingerprint is not valid. Copy it from the operation details, or leave it out of the lookup.')
    =/  receipt  (operation-receipt-at:effects operating.state u.epoch u.operation digest)
    (respond-page eyre-id [%activity `receipt] ~)
  ::
      [[~ [%apps %seer %settings ~]] ~]
    (respond-page eyre-id [%settings ~] ~)
  ::
      [[~ [%apps %seer %operation-result ~]] *]
    =/  epoch  (slaw %da (fall (get-arg args.request-line 'idempotency-epoch') ''))
    =/  operation  (fall (get-arg args.request-line 'operation-id') '')
    =/  expected  (get-arg args.request-line 'digest')
    =/  digest=(unit @ux)  ?~(expected ~ (slaw %ux u.expected))
    ?:  ?|  ?=(~ epoch)
            =('' operation)
            !(bounded-text:ev operation 128)
            ?&(?=(^ expected) ?=(~ digest))
        ==
      (respond-payload eyre-id invalid-operation-query)
    =/  receipt  (operation-receipt-at:effects operating.state u.epoch operation digest)
    (respond-payload eyre-id (json-response:gen (receipt-json:effects receipt 32.768)))
  ::
      [[~ [%apps %seer ~]] ~]
    (respond-page eyre-id [%review ~] ~)
      [[~ [%apps %seer %review ~]] ~]
    (respond-page eyre-id [%review ~] ~)
  ::  the review page with the answers of one cloze card revision
  ::
      [[~ [%apps %seer %review %reveal ~]] *]
    (respond-page eyre-id [%review (get-arg args.request-line 'head')] ~)
      [[~ [%apps %seer %inbox ~]] ~]
    (respond-page eyre-id [%inbox ~] ~)
      [[[~ %png] [%apps %seer %tile ~]] ~]
    %+  respond-payload  eyre-id
    (png-response:gen (as-octs:mimes:html seer-tile))
      [[[~ %js] [%apps %seer %htmx-min ~]] ~]
    %+  respond-payload  eyre-id
    (js-response:gen (as-octs:mimes:html htmx-src))
      [[[~ %js] [%apps %seer %rwkv-loader ~]] ~]
    %+  respond-payload  eyre-id
    (js-response:gen (as-octs:mimes:html rwkv-loader-src))
  ::  the rwkv store; on-poke answers anyone but the owner with 403. a
  ::  cached copy is reused only under the same session cookie
  ::
      [[~ [%apps %seer %rwkv ~]] ~]
    =/  used  (rwkv-store-bytes rwkv-blobs.state)
    =/  blobs
      %+  turn  ~(tap by rwkv-blobs.state)
      |=  [sha=@ux *]
      [%s (crip ((x-co:co 64) sha))]
    %+  respond-payload  eyre-id
    %-  json-response:gen
    %-  pairs:enjs:format
    :~  ['used' (numb:enjs:format used)]
        ['cap' (numb:enjs:format rwkv-store-cap)]
        ['remaining' (numb:enjs:format (sub rwkv-store-cap (min used rwkv-store-cap)))]
        ['blobs' [%a blobs]]
    ==
  ::
      [[~ [%apps %seer %rwkv @t ~]] ~]
    =/  blob  (biff (rwkv-blob-sha i.t.t.t.site.request-line) ~(get by rwkv-blobs.state))
    ?~  blob  (respond-payload eyre-id not-found:gen)
    %+  respond-payload  eyre-id
    :_  `data.u.blob
    :-  200
    :~  ['content-type' type.u.blob]
        ['cache-control' 'private, max-age=31536000, immutable']
        ['vary' 'Cookie']
    ==
  ::  the aero ios shell opens its native seer screen when this hint parses.
  ::
      [[[~ %json] [%apps %seer %aero ~]] ~]
    %+  respond-payload  eyre-id
    %-  json-response:gen
    (pairs:enjs:format ~[['module' s+'seer'] ['minVersion' s+'1.0.0']])
      [[~ [%apps %seer %stacks ~]] ~]
    (respond-page eyre-id [%stacks ~] ~)
      [[~ [%apps %seer %subscriptions ~]] ~]
    (respond-page eyre-id [%subscriptions ~] ~)
      [[~ [%apps %seer %stack @t @t ~]] *]
    =/  owner  (slaw %p i.t.t.t.site.request-line)
    =/  name   (@tas i.t.t.t.t.site.request-line)
    ?.  ?&(?=(^ owner) (valid-slug name))
      (respond-payload eyre-id not-found:gen)
    =.  fragment  (stack-fragment-target u.owner name args.request-line)
    =/  dsk     (get-arg args.request-line 'desk')
    =/  qry     (get-arg args.request-line 'q')
    =/  pick    (get-arg args.request-line 'pick')
    =/  remote  (get-arg args.request-line 'remote')
    ?:  &(?=(~ dsk) ?=(~ qry) ?=(~ pick) ?=(~ remote))
      (respond-page eyre-id [%stack u.owner name] ~)
    %^    respond-page
        eyre-id
      :*  %stack-browse
          u.owner
          name
          (fall dsk '')
          (fall qry '')
          (fall pick '')
          (fall remote '')
      ==
    ~
      [[~ [%apps %seer %clay-browse ~]] *]
    (respond-clay-browse eyre-id args.request-line)
  ::  preserve the old json endpoints for cli and external integrations.
  ::
      [[[~ %json] [%seer %update-review ~]] ~]
    %+  respond-payload  eyre-id
    %-  json-response:gen
    [%a (turn all-reviews review-to-json)]
      [[[~ %json] [%seer %learn @t ?(~ [@t ~])]] ~]
    =/  ids  t.t.site.request-line
    ?.  (levy `(list @t)`ids valid-slug)  (respond-payload eyre-id not-found:gen)
    =/  deck  (~(get by stacks) (@tas i.ids))
    ?~  deck  (respond-payload eyre-id not-found:gen)
    ?~  t.ids
      (respond-payload eyre-id (json-response:gen (stack-status-to-json u.deck)))
    =/  row  (~(get by items.u.deck) (@tas i.t.ids))
    ?~  row  (respond-payload eyre-id not-found:gen)
    (respond-payload eyre-id (json-response:gen (status-to-json learn.u.row)))
      [[[~ %json] [%seer %stacks ~]] ~]
    %+  respond-payload  eyre-id
    (json-response:gen state-to-json)
  ::  legacy links now land on the repaired ui.
  ::
      [[~ [%seer ~]] ~]
    (respond-payload eyre-id (redirect:gen '/apps/seer/review'))
      [[~ [%seer @ ~]] ~]
    (respond-payload eyre-id (redirect:gen '/apps/seer/review'))
  ==
::
++  web-post
  |=  [eyre-id=@ta =request-line fields=(map @t @t)]
  ^-  (quip card _state)
  ?+  request-line
    (respond-payload eyre-id not-found:gen)
  ::
      [[~ [%apps %seer %actions %begin-capture ~]] ~]
    %:  apply-web-action  eyre-id
      [%begin-capture (form-id 'capture') (form-got fields 'title') (form-got fields 'goal') (form-got fields 'source') 'operator']
      [%inbox ~]
      `'Card draft created. Add sources, then prepare it for the assistant.'
    ==
      [[~ [%apps %seer %actions %start-change ~]] ~]
    (apply-web-action eyre-id [%start-change (slug-reference (form-got fields 'change-id'))] [%inbox ~] ~)
      [[~ [%apps %seer %actions %prepare-capture ~]] ~]
    =/  id  (slug-reference (form-got fields 'capture'))
    =/  selections  (form-selections fields [%capture id])
    ?~  selections  (respond-page eyre-id [%inbox ~] `source-unavailable)
    =/  model  (~(got by models.state) (slav %tas (form-got fields 'model')))
    %:  apply-web-action  eyre-id
      [%prepare-capture id model u.selections (need (rush (form-got fields 'max-bytes') dim:ag)) (need (rush (form-got fields 'excerpt-bytes') dim:ag))]
      [%inbox ~]
      `'Sources prepared. Review the exact text before sending it to the assistant.'
    ==
      [[~ [%apps %seer %actions %rename-context-source ~]] ~]
    (apply-web-action eyre-id [%rename-context-source (slug-reference (form-got fields 'context-id')) (form-got fields 'label')] (form-return fields) `'Source renamed.')
      [[~ [%apps %seer %actions %set-context-egress ~]] ~]
    =/  providers=(set ai-provider)  ~
    =?  providers  =('1' (form-got fields 'codex'))  (~(put in providers) %codex)
    =?  providers  =('1' (form-got fields 'claude'))  (~(put in providers) %claude)
    %:  apply-web-action(form-fence `(form-got fields 'policy-revision'))
      eyre-id
      [%set-context-egress (slug-reference (form-got fields 'context-id')) providers]
      (form-return fields)
      `'Source sharing permissions updated.'
    ==
      [[~ [%apps %seer %actions %cancel-work ~]] ~]
    =/  key=entity-key
      %-  need
      %-  (soft entity-key)
      [(slav %tas (form-got fields 'work-kind')) (slav %p (form-got fields 'work-owner')) (slug-reference (form-got fields 'work-scope')) (slug-reference (form-got fields 'work-id'))]
    (apply-web-action eyre-id [%cancel-work key] (form-return fields) `'Work cancelled. Later results will not be applied.')
      [[~ [%apps %seer %actions %archive-orphan-contexts ~]] ~]
    (apply-web-action eyre-id [%archive-orphan-contexts ~] [%settings ~] `'Unlinked sources archived. History is retained.')
      [[~ [%apps %seer %actions %collect-retained ~]] ~]
    (apply-web-action eyre-id [%collect-retained ~] [%settings ~] `'Unused saved source text removed.')
      [[~ [%apps %seer %actions %retire-operation-epoch ~]] ~]
    (apply-web-action eyre-id [%retire-operation-epoch ~] [%settings ~] `'Operation history cleared. Older forms can no longer submit actions.')
      [[~ [%apps %seer %actions %purge-evidence ~]] ~]
    (apply-web-action eyre-id [%purge-evidence (silt ~[(slav %ux (form-got fields 'snapshot-ref'))])] [%settings ~] `'Saved source text deleted. Requests that relied on it can no longer use that text.')
      [[~ [%apps %seer %actions %new-stack ~]] ~]
    =/  name   (slav %tas (form-got fields 'name'))
    =/  title  (form-got fields 'title')
    %:  apply-web-action
      eyre-id
      [%new-stack name title *items]
      [%stacks ~]
      `'Stack created.'
    ==
  ::
      [[~ [%apps %seer %actions %new-item ~]] ~]
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    =/  item-name   (slav %tas (form-got fields 'name'))
    =/  title       (form-got fields 'title')
    =/  front       (form-got fields 'front')
    =/  back        (form-got fields 'back')
    =/  act=action
      :*  %new-item
          our.bol
          our.bol
          stack-name
          item-name
          title
          [read=*rule:clay write=*rule:clay]
          front
          back
      ==
    %:  apply-web-action
      eyre-id
      act
      [%stack our.bol stack-name]
      `'Card added.'
    ==
  ::
      [[~ [%apps %seer %actions %approve-proposal ~]] ~]
    =/  capture-id   (slug-reference (form-got fields 'capture'))
    =/  proposal-id  (slug-reference (form-got fields 'proposal'))
    %:  apply-web-action
      eyre-id
      [%approve-proposal capture-id proposal-id (slav %ux (form-got fields 'digest'))]
      [%inbox ~]
      `'Card approved and queued for review.'
    ==
  ::
      [[~ [%apps %seer %actions %reject-proposal ~]] ~]
    =/  capture-id   (slug-reference (form-got fields 'capture'))
    =/  proposal-id  (slug-reference (form-got fields 'proposal'))
    %:  apply-web-action(form-fence (~(get by fields) 'proposal-artifact'))
      eyre-id
      [%reject-proposal capture-id proposal-id (optional-form-text fields 'reason')]
      [%inbox ~]
      `'Proposal rejected.'
    ==
  ::
      [[~ [%apps %seer %actions %discard-capture ~]] ~]
    =/  capture-id  (slug-reference (form-got fields 'capture'))
    %:  apply-web-action(form-fence `(form-got fields 'proposals-digest'))
      eyre-id
      [%discard-capture capture-id]
      [%inbox ~]
      `'Remaining proposals cleared.'
    ==
  ::
      [[~ [%apps %seer %actions %delete-capture ~]] ~]
    =/  capture-id  (slug-reference (form-got fields 'capture'))
    %:  apply-web-action
      eyre-id
      [%delete-capture capture-id]
      [%inbox ~]
      `'Card draft history removed.'
    ==
  ::
      [[~ [%apps %seer %actions %review-stack ~]] ~]
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    %:  apply-web-action
      eyre-id
      [%review-stack our.bol stack-name]
      [%review ~]
      `'Stack added to the review queue.'
    ==
  ::
  ::  old pages may omit head-revision. when present, even an empty
  ::  revision must pass the same check as a conditional answer.
  ::
      [[~ [%apps %seer %actions %answer ~]] ~]
    %:  apply-web-action(form-fence (~(get by fields) 'head-revision'))
      eyre-id
      (form-answer fields)
      [%review ~]
      ~
    ==
  ::  the review page's grade forms post here. the answer is recorded
  ::  only while the card it names is the review head at the
  ::  head-revision it cites and the grade and any copy can be applied
  ::  together. a missing head-revision is an empty
  ::  one, which matches none. an older desk has no such route, so it
  ::  answers 404 and grades nothing.
  ::
      [[~ [%apps %seer %actions %conditional-answer ~]] ~]
    %:  apply-web-action(form-fence `(form-got fields 'head-revision'))
      eyre-id
      (form-answer fields)
      [%review ~]
      ~
    ==
  ::
      [[~ [%apps %seer %actions %rwkv-predictions ~]] ~]
    ::  a background request: answer with the receipt, not a page
    ::
    =/  act  (rwkv-predictions-form fields)
    ?~  act
      %+  respond-payload  eyre-id
      (json-status 400 (error-json 'invalid-predictions' 'predictions'))
    =^  ran  state  (web-command(form-fence (~(get by fields) 'now-ms')) u.act)
    ?~  ran
      %+  respond-payload  eyre-id
      (json-status 400 (error-json 'invalid-operation' 'operation'))
    :_  state
    %+  weld  cards.u.ran
    %+  give-simple-payload:app  eyre-id
    %+  json-status
      ?:(=(%ok status.receipt.u.ran) 200 409)
    (receipt-json:effects receipt.u.ran 32.768)
  ::
      [[~ [%apps %seer %actions %request-change ~]] ~]
    =/  prompt  (form-got fields 'prompt')
    =/  target  (need ((soft change-target) (form-got fields 'target')))
    =/  model-id  (slav %tas (form-got fields 'model'))
    =/  maybe-profile  (generation-model model-id)
    ?~  maybe-profile  (respond-model-unavailable eyre-id [%inbox ~])
    =/  change-id  (form-id 'change')
    %:  apply-web-action
      eyre-id
      [%request-change change-id target u.maybe-profile prompt %.n]
      [%inbox ~]
      `'Draft created. Choose Prepare changes when ready.'
    ==
  ::
      [[~ [%apps %seer %actions %apply-change ~]] ~]
    =/  change-id  (slug-reference (form-got fields 'change-id'))
    %:  apply-web-action
      eyre-id
      [%apply-change change-id (slav %ux (form-got fields 'digest'))]
      [%inbox ~]
      `'Change plan approved.'
    ==
  ::
      [[~ [%apps %seer %actions %reject-change ~]] ~]
    =/  change-id  (slug-reference (form-got fields 'change-id'))
    %:  apply-web-action
      eyre-id
      [%reject-change change-id]
      [%inbox ~]
      `'Request closed. No proposed changes were applied.'
    ==
  ::
      [[~ [%apps %seer %actions %retry-change ~]] ~]
    =/  change-id  (slug-reference (form-got fields 'change-id'))
    %:  apply-web-action
      eyre-id
      [%retry-change change-id]
      [%inbox ~]
      ~
    ==
  ::
      [[~ [%apps %seer %actions %delete-change ~]] ~]
    =/  change-id  (slug-reference (form-got fields 'change-id'))
    %:  apply-web-action
      eyre-id
      [%delete-change change-id]
      [%inbox ~]
      `'Change history removed.'
    ==
  ::
      [[~ [%apps %seer %actions %add-context-source ~]] ~]
    =/  scope  (form-scope fields)
    =/  kind  (need ((soft context-kind) (slav %tas (form-got fields 'kind'))))
    =/  locator
      ?:  =(%web kind)  (form-got fields 'web-locator')
      (form-got fields 'locator')
    =/  label  (form-got fields 'label')
    =?  label  =('' label)
      ?:  =(%note kind)  'Context note'
      (end [3 (floor-boundary:ev locator 240)] locator)
    %:  apply-web-action  eyre-id
      [%add-context-source (form-id 'ctx') scope kind label locator (form-got fields 'content')]
      (form-return fields)
      `'Source added. Check whether its text is ready.'
    ==
  ::
      [[~ [%apps %seer %actions %remove-context-source ~]] ~]
    =/  context-id  (slug-reference (form-got fields 'context-id'))
    %:  apply-web-action
      eyre-id
      [%remove-context-source context-id]
      (form-return fields)
      `'Source removed from future requests.'
    ==
  ::
      [[~ [%apps %seer %actions %retry-context-source ~]] ~]
    =/  context-id  (slug-reference (form-got fields 'context-id'))
    %:  apply-web-action
      eyre-id
      [%retry-context-source context-id]
      (form-return fields)
      `'Web source queued again.'
    ==
  ::
      [[~ [%apps %seer %actions %refresh-context-source ~]] ~]
    =/  context-id  (slug-reference (form-got fields 'context-id'))
    %:  apply-web-action
      eyre-id
      [%refresh-context-source context-id]
      (form-return fields)
      `'Refreshing from the source file.'
    ==
  ::
      [[~ [%apps %seer %actions %browse-remote-manifest ~]] ~]
    =/  owner       (slav %p (form-got fields 'owner'))
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    =/  ship-raw    (form-got fields 'ship')
    =/  who=(unit @p)  (slaw %p ship-raw)
    ?~  who
      %^    respond-page
          eyre-id
        [%stack owner stack-name]
      `'Enter a ship name like ~sampel-palnet.'
    ?:  =(our.bol u.who)
      %^    respond-page
          eyre-id
        [%stack owner stack-name]
      `'That is this ship. Use the browser above for local files.'
    %:  apply-web-action
      eyre-id
      [%fetch-remote-manifest u.who]
      [%stack-browse owner stack-name '' '' '' (scot %p u.who)]
      ~
    ==
  ::
      [[~ [%apps %seer %actions %share-clay-context ~]] ~]
    =/  owner       (slav %p (form-got fields 'owner'))
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    =/  maybe-pax   (parse-clay-path (form-got fields 'path'))
    ?~  maybe-pax
      %^    respond-page
          eyre-id
        [%stack owner stack-name]
      `'Use a desk-first path like /base/gen/hood/hi/hoon.'
    %:  apply-web-action
      eyre-id
      [%share-clay-context u.maybe-pax]
      [%stack owner stack-name]
      `'Shared publicly for other ships.'
    ==
  ::
      [[~ [%apps %seer %actions %unshare-clay-context ~]] ~]
    =/  owner       (slav %p (form-got fields 'owner'))
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    =/  maybe-pax   (parse-clay-path (form-got fields 'path'))
    ?~  maybe-pax
      (respond-page eyre-id [%stack owner stack-name] ~)
    %:  apply-web-action
      eyre-id
      [%unshare-clay-context u.maybe-pax]
      [%stack owner stack-name]
      `'No longer listed for other ships.'
    ==
  ::
      [[~ [%apps %seer %actions %ask-card ~]] ~]
    =/  owner          (slav %p (form-got fields 'owner'))
    =/  stack-name     (slug-reference (form-got fields 'stack'))
    =/  item-name      (slug-reference (form-got fields 'item'))
    =/  prompt         (form-got fields 'question')
    =/  mode           (need ((soft assistant-mode) (form-got fields 'mode')))
    =/  target-page=page:index
      (fall (review-return (form-got fields 'return')) [%stack owner stack-name])
    =/  model-id  (slav %tas (form-got fields 'model'))
    =/  maybe-profile  (generation-model model-id)
    ?~  maybe-profile  (respond-model-unavailable eyre-id target-page)
    =/  profile=assistant-model  u.maybe-profile
    =/  question-id  (form-id 'q')
    =/  selections  (form-selections fields [%stack owner stack-name `item-name])
    ?~  selections  (respond-page eyre-id target-page `source-unavailable)
    %:  apply-web-action(form-fence (submitted-version 'incarnation'))
      eyre-id
      :*  %ask-card
          question-id
          owner
          stack-name
          item-name
          mode
          profile
          prompt
          u.selections
          (need (rush (form-got fields 'max-bytes') dim:ag))
          (need (rush (form-got fields 'excerpt-bytes') dim:ag))
      ==
      target-page
      ~
    ==
  ::
      [[~ [%apps %seer %actions %request-login ~]] ~]
    =/  provider  form-provider
    =/  login-id=@tas
      ?:(=(%claude provider) %login-claude %login-codex)
    =/  target-page  (login-return (form-got fields 'return'))
    %:  apply-web-action
      eyre-id
      [%request-login login-id provider]
      target-page
      ~
    ==
  ::
      [[~ [%apps %seer %actions %request-logout ~]] ~]
    (apply-web-action eyre-id [%clear-account form-provider] [%settings ~] `'Signed out on this ship. The provider account itself is unchanged.')
  ::
      [[~ [%apps %seer %actions %import-account ~]] ~]
    =/  provider  form-provider
    =/  parsed  (parse-pasted:oa provider now.bol (form-got fields 'credentials'))
    ?~  parsed
      (respond-page eyre-id [%settings ~] `'Seer could not read those credentials. Paste the complete credential JSON, a setup token, or an API key.')
    %:  apply-web-action
      eyre-id
      [%import-account provider method.u.parsed access.u.parsed refresh.u.parsed account.u.parsed expires.u.parsed scopes.u.parsed]
      [%settings ~]
      `'Provider sign-in saved on this ship.'
    ==
  ::
      [[~ [%apps %seer %actions %refresh-catalog ~]] ~]
    (apply-web-action eyre-id [%refresh-catalog form-provider] [%settings ~] `'Model list requested from the provider.')
  ::
      [[~ [%apps %seer %actions %submit-login-code ~]] ~]
    =/  login-id  (slug-reference (form-got fields 'login-id'))
    =/  code      (form-got fields 'code')
    =/  target-page  (login-return (form-got fields 'return'))
    %:  apply-web-action
      eyre-id
      [%submit-login-code login-id code]
      target-page
      ~
    ==
  ::
      [[~ [%apps %seer %actions %cancel-login ~]] ~]
    =/  login-id  (slug-reference (form-got fields 'login-id'))
    =/  target-page  (login-return (form-got fields 'return'))
    %:  apply-web-action
      eyre-id
      [%cancel-login login-id]
      target-page
      ~
    ==
  ::
      [[~ [%apps %seer %actions %retry-login ~]] ~]
    =/  login-id  (slug-reference (form-got fields 'login-id'))
    =/  target-page  (login-return (form-got fields 'return'))
    %:  apply-web-action
      eyre-id
      [%retry-login login-id]
      target-page
      ~
    ==
  ::
      [[~ [%apps %seer %actions %retry-card-question ~]] ~]
    =/  question-id  (slug-reference (form-got fields 'question-id'))
    =/  owner        (slav %p (form-got fields 'owner'))
    =/  stack-name   (slug-reference (form-got fields 'stack'))
    =/  target-page=page:index
      (fall (review-return (form-got fields 'return')) [%stack owner stack-name])
    %:  apply-web-action
      eyre-id
      [%retry-card-question question-id]
      target-page
      ~
    ==
  ::
      [[~ [%apps %seer %actions %delete-card-question ~]] ~]
    =/  question-id  (slug-reference (form-got fields 'question-id'))
    =/  owner        (slav %p (form-got fields 'owner'))
    =/  stack-name   (slug-reference (form-got fields 'stack'))
    =/  target-page=page:index
      (fall (review-return (form-got fields 'return')) [%stack owner stack-name])
    %:  apply-web-action
      eyre-id
      [%delete-card-question question-id]
      target-page
      `'Assistant request dismissed.'
    ==
  ::
      [[~ [%apps %seer %actions %raise-item ~]] ~]
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    =/  item-name   (slug-reference (form-got fields 'item'))
    %:  apply-web-action
      eyre-id
      [%raise-item our.bol stack-name item-name]
      [%stack our.bol stack-name]
      `'Card added to the review queue.'
    ==
  ::
      [[~ [%apps %seer %actions %delete-item ~]] ~]
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    =/  item-name   (slug-reference (form-got fields 'item'))
    %:  apply-web-action(form-fence (submitted-version 'incarnation'))
      eyre-id
      [%delete-item stack-name item-name]
      [%stack our.bol stack-name]
      `'Card deleted.'
    ==
  ::
      [[~ [%apps %seer %actions %delete-stack ~]] ~]
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    %:  apply-web-action(form-fence (submitted-version 'incarnation'))
      eyre-id
      [%delete-stack our.bol stack-name]
      [%stacks ~]
      `'Stack deleted.'
    ==
  ::
      [[~ [%apps %seer %actions %import ~]] ~]
    =/  ship        (slav %p (form-got fields 'ship'))
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    %:  apply-web-action
      eyre-id
      [%import ship stack-name]
      [%subscriptions ~]
      `'Subscription requested.'
    ==
  ::
      [[~ [%apps %seer %actions %copy-stack ~]] ~]
    =/  owner       (slav %p (form-got fields 'owner'))
    =/  stack-name  (slug-reference (form-got fields 'stack'))
    %:  apply-web-action
      eyre-id
      [%copy-stack owner stack-name %.n]
      [%stacks ~]
      `'Stack copied.'
    ==
  ==
::
++  form-id
  |=  prefix=@t
  ^-  @tas
  =/  suffix  (scot %uv (shax (jam [(form-got form-fields 'idempotency-epoch') (form-got form-fields 'operation-id')])))
  (slav %tas (crip "{(trip prefix)}-{(skip (trip suffix) |=(ch=@ =('.' ch)))}"))
::
::  keep the submitted text, including empty or malformed fields, in
::  the receipt digest. only the exact pair the page prints can match.
::
++  submitted-version
  |=  first=@t
  ^-  (unit @)
  `(jam [(form-got form-fields first) (form-got form-fields 'content-revision')])
::
++  form-provider
  ^-  ai-provider
  (need ((soft ai-provider) (form-got form-fields 'provider')))
::
++  optional-form-text
  |=  [fields=(map @t @t) key=@t]
  ^-  (unit @t)
  =/  value  (form-got fields key)
  ?:  =('' value)  ~
  `value
::
::  Imported stacks, cards and planner work can have digit-leading IDs.
::  Only new browser names must parse as Hoon symbols.
::
++  slug-reference
  |=  id=@t
  ^-  @tas
  ?>  (valid-slug id)
  (@tas id)
::
++  form-scope
  |=  fields=(map @t @t)
  ^-  context-scope
  =/  kind  (form-got fields 'scope-kind')
  ?:  =('capture' kind)  [%capture (slug-reference (form-got fields 'scope-id'))]
  ?:  =('change' kind)  [%change (slug-reference (form-got fields 'scope-id'))]
  =/  card  (optional-form-text fields 'card')
  [%stack (slav %p (form-got fields 'owner')) (slug-reference (form-got fields 'stack')) (bind card slug-reference)]
::
::  'review', or 'review/' and the card revision to keep revealed
::
++  review-return
  |=  target=@t
  ^-  (unit page:index)
  ?:  =('review' target)  `[%review ~]
  ?.  =('review/' (end [3 7] target))  ~
  `[%review `(rsh [3 7] target)]
::
++  login-return
  |=  target=@t
  ^-  page:index
  ?:  =('settings' target)  [%settings ~]
  ?:  =('inbox' target)  [%inbox ~]
  [%review ~]
::
++  form-return
  |=  fields=(map @t @t)
  ^-  page:index
  =/  target  (form-got fields 'return')
  ?:  =('inbox' target)  [%inbox ~]
  =/  study  (review-return target)
  ?^  study  u.study
  ?:  =('settings' target)  [%settings ~]
  =/  owner  (slaw %p (form-got fields 'owner'))
  =/  stack  (form-got fields 'stack')
  ?~  owner  [%inbox ~]
  ?.  (valid-slug stack)  [%inbox ~]
  [%stack u.owner (@tas stack)]
::
++  source-unavailable
  'A selected source is no longer available. Reload and choose sources again.'
::
++  form-selections
  |=  [fields=(map @t @t) scope=context-scope]
  ^-  (unit (list evidence-selection))
  =/  available
    |=  source=context-source
    ?&(active.source (scope-applies:ev scope.source scope))
  ::  check submitted ids too, since a removed source may be gone entirely
  ::
  =/  valid
    %+  levy  ~(tap by fields)
    |=  [key=@t value=@t]
    ?.  ?&  =('1' value)
            =('context-' (end [3 8] key))
            !=('context-id' key)
        ==
      %.y
    =/  source  (~(get by contexts.state) (@tas (rsh [3 8] key)))
    ?&(?=(^ source) (available u.source))
  ?.  valid  ~
  :-  ~
  %+  murn  ~(tap by contexts.state)
  |=  [id=@tas source=context-source]
  ?.  (available source)  ~
  =/  include  =('1' (form-got fields (crip "context-{(trip id)}")))
  `[id 0 ~ include include]
::
++  admission-notice
  |=  key=entity-key
  ^-  @t
  =/  job  (~(got by jobs.operating.state) key)
  ?+  execution.job  'Request could not start. Check its details.'
    %running    'Request dispatched.'
    %succeeded  'Reused a saved answer.'
    %queued
      ?:  =(`%sign-in-required stop-reason.job)
        'Request queued. Sign in to resume it.'
      'Request queued.'
  ==
::
++  apply-web-action
  |=  [eyre-id=@ta act=action page=page:index notice=(unit @t)]
  ^-  (quip card _state)
  =/  prior  receipts.operating.state
  =^  ran  state  (web-command act)
  ?~  ran
    (respond-page eyre-id page `'This page is out of date. Reload it before trying again.')
  =/  receipt  receipt.u.ran
  ::  Render the actual admission, including reuse during dispatch.
  =/  admission
    ?&  =(%ok status.receipt)
        ?=(?(%ask-card %retry-card-question %start-change %retry-change) -.act)
    ==
  =/  replay  (~(has by prior) [epoch.receipt id.receipt])
  =^  started  state
    ?.  ?&(admission !replay)  [~ state]
    =.  form-fence  ~
    dispatch-provider-work
  =.  notice
    ?:  =(%ok status.receipt)
      ?:  =(%no-change reason.receipt)  `'No change was needed.'
      ?:  admission
        ?:  replay  `'Request already submitted.'
        `(admission-notice (need work.receipt))
      notice
    `(operation-outcome receipt)
  =/  reviews  all-reviews
  =/  payload  (render-action-page page notice reviews)
  ::  Some refusals render a 200 page. Confirm only a recorded grade.
  =/  grade  ?&(?=(%answered-item -.act) ?=(^ form-fence))
  =?  headers.response-header.payload  ?&(grade =(%ok status.receipt))
    [['seer-grade' 'accepted'] headers.response-header.payload]
  =?  status-code.response-header.payload  ?&(grade =(%conflict status.receipt))  409
  :_  (stamp-shown page reviews)
  %+  weld  (weld cards.u.ran started)
  (give-simple-payload:app eyre-id payload)
::
::  +web-command: apply one browser action under the form's operation
::  envelope. ~ when the envelope is malformed. a conditional form's
::  digest covers the revision it cites (+payload-digest)
::
++  web-command
  |=  act=action
  ^-  [(unit [cards=(list card) receipt=operation-receipt]) _state]
  =/  epoch  (slaw %da (form-got form-fields 'idempotency-epoch'))
  =/  operation  (form-got form-fields 'operation-id')
  ?~  epoch  [~ state]
  ?.  ?&(!=('' operation) (bounded-text:ev operation 128))  [~ state]
  ::  keep the fence present even if an old page omitted the fields
  =?  form-fence  ?=(?(%cancel-work %retry-card-question %delete-card-question %retry-change) -.act)
    :-  ~
    %-  jam
    :*  (form-got form-fields 'work-incarnation')
        (form-got form-fields 'work-attempt')
        (form-got form-fields 'work-execution')
    ==
  =/  cmd  (make-command u.epoch operation act)
  =.  digest.cmd  (payload-digest form-fence act)
  =^  cards  state  (apply-command(operator-authorized %.y) cmd)
  :_  state
  `[cards (operation-receipt-at:effects operating.state u.epoch operation `digest.cmd)]
::
::  +rwkv-predictions-form: the loader's batch. .predictions is a JSON
::  array, so any card key round-trips; one bad row rejects the batch.
::
++  rwkv-predictions-form
  |=  fields=(map @t @t)
  ^-  (unit action)
  =/  raw-head  (form-got fields 'head')
  =/  raw-artifact  (form-got fields 'artifact')
  ?.  &(!=('' raw-head) (lte (met 3 raw-head) 20))  ~
  ?.  &(!=('' raw-artifact) (lte (met 3 raw-artifact) 64))  ~
  =/  top  (rush raw-head dem)
  ?~  top  ~
  =/  artifact  (rush raw-artifact hex)
  ?~  artifact  ~
  =/  parse-ppm
    |=  value=json
    ^-  (unit @ud)
    ?.  ?=([%n *] value)  ~
    ?:  (gth (met 3 p.value) 7)  ~
    =/  ppm  (rush p.value dem)
    ?~  ppm  ~
    ?.  (lte u.ppm 1.000.000)  ~
    ppm
  ::  the replay takes only answers to our own cards, so every row the
  ::  loader sends names our ship: match its text before parsing a ship
  ::
  =/  our-text  (scot %p our.bol)
  =/  parse-owner
    |=  owner=@t
    ^-  (unit @p)
    ?:  =(our-text owner)  `our.bol
    (rush owner ;~(pfix sig fed:ag))
  =/  rows
    %+  biff  (de:json:html (form-got fields 'predictions'))
    =,  dejs-soft:format
    (ar (ot ~[owner+(ci parse-owner so) stack+so item+so ppm+parse-ppm]))
  ?~  rows  ~
  =/  r=(map card-key @rd)
    %-  malt
    %+  turn  u.rows
    |=  [who=@p stak=@t name=@t ppm=@ud]
    :-  `card-key`[who (@tas stak) (@tas name)]
    (div:rd (sun:rd ppm) (sun:rd 1.000.000))
  ::  a repeated card would silently lose a row in the map
  ::
  ?.  =(~(wyt by r) (lent u.rows))  ~
  `[%rwkv-predictions u.top u.artifact r]
::
++  invalid-operation-query
  (json-status 400 (error-json 'invalid-query' 'operation receipt'))
::
++  json-status
  |=  [status=@ud body=json]
  ^-  simple-payload:http
  =/  payload  (json-response:gen body)
  payload(status-code.response-header status)
::
++  render-action-page
  |=  [page=page:index notice=(unit @t) reviews=(list review)]
  ^-  simple-payload:http
  =/  payload  (render-page page notice reviews)
  =.  headers.response-header.payload
    :-  ['HX-Push-Url' (page-url page)]
    headers.response-header.payload
  payload
::
++  page-url
  |=  page=page:index
  ^-  @t
  ?-  -.page
    %review         '/apps/seer/review'
    %inbox          '/apps/seer/inbox'
    %stacks         '/apps/seer/stacks'
    %subscriptions  '/apps/seer/subscriptions'
    %activity       '/apps/seer/activity'
    %settings       '/apps/seer/settings'
    %stack          (crip (stack-url:index +.page))
    %stack-browse   (crip (stack-url:index owner.page name.page))
  ==
::
++  respond-model-unavailable
  |=  [eyre-id=@ta page=page:index]
  ^-  (quip card _state)
  =/  message=@t
    %+  rap  3
    :~  'That assistant model is unavailable. Select another '
        'model before you send the request again.'
    ==
  (respond-page eyre-id page `message)
::
++  stack-fragment-target
  |=  [owner=@p name=@tas args=(list [k=@t v=@t])]
  ^-  (unit stack-fragment:index)
  ?.  htmx-request  ~
  =/  kind  (get-arg args 'fragment')
  ?~  kind  ~
  =/  item  (bind (get-arg args 'item') |=(id=@t (@tas id)))
  =/  remote  (get-arg args 'remote')
  ::  Require exactly the fields for one poll, including no duplicates.
  ?.  =((lent args) ?:(?&(?=(~ item) ?=(~ remote)) 1 2))  ~
  ?:  ?&(?=(^ item) !(valid-slug u.item))  ~
  ?.  (context-scope-exists [%stack owner name item])  ~
  ?^  remote
    ?.  ?&  =('remote' u.kind)
            ?=(^ (slaw %p u.remote))
        ==
      ~
    `[%remote u.remote]
  ?:  =('sources' u.kind)  `[%sources item]
  ?.  ?&(=('questions' u.kind) ?=(^ item))  ~
  `[%questions u.item]
::
++  respond-page
  |=  [eyre-id=@ta page=page:index notice=(unit @t)]
  ^-  (quip card _state)
  =/  reviews  all-reviews
  :_  (stamp-shown page reviews)
  %+  give-simple-payload:app  eyre-id
  (render-page page notice reviews)
::
::  +stamp-shown: record when the review page first shows its head card,
::  so the answer can log shown-at. A reload keeps the first stamp.
::  .reviews is the queue the page rendered.
::
++  stamp-shown
  |=  [page=page:index reviews=(list review)]
  ^+  state
  ?.  ?=(%review -.page)  state
  ?~  reviews  state
  =/  key=card-key  i.reviews
  ?:  (~(has by pending-show.state) key)  state
  state(pending-show (~(put by pending-show.state) key now.bol))
::
::  A reused card key must not inherit the previous card's first show.
::
++  retain-shows
  |=  keys=(list entity-key)
  ^+  pending-show.state
  =/  pending  pending-show.state
  |-
  ?:  =(~ pending)  ~
  ?~  keys  pending
  =/  key  i.keys
  ?.  =(%card kind.key)  $(keys t.keys)
  ?:  present:(~(got by versions.operating.state) key)  $(keys t.keys)
  $(keys t.keys, pending (~(del by pending) [owner.key scope.key id.key]))
::
++  form-version-current
  |=  key=entity-key
  ^-  ?
  ?~  form-fence  %.y
  =/  ver  (~(get by versions.operating.state) key)
  ?~  ver  %.n
  ?&  present.u.ver
      =(u.form-fence (jam [(scot %ud incarnation.u.ver) (scot %ud content-revision.u.ver)]))
  ==
::
++  work-form-current
  |=  key=entity-key
  ^-  ?
  ?~  form-fence  %.y
  =/  ver  (~(get by versions.operating.state) key)
  =/  job  (~(get by jobs.operating.state) key)
  ?~  ver  %.n
  ?~  job  %.n
  ?&  present.u.ver
      =(u.form-fence (jam [(scot %ud incarnation.u.ver) (scot %ud attempt.u.job) execution.u.job]))
  ==
::
::  all grades must address the intended card and slot. only a
::  conditional answer must also match the head and its revision.
::
++  answer-refusal
  |=  rev=review
  ^-  (unit @tas)
  =/  refusal  (misaddressed-grade our.bol rev (context-stack who.rev stack.rev))
  =/  fence  form-fence
  ?~  fence  refusal
  =/  reviews  all-reviews
  ?.  ?&(?=(^ reviews) =(rev i.reviews))  `%review-head-moved
  ?.  =(u.fence (review-revision rev))  `%review-card-changed
  refusal
::
++  respond-payload
  |=  [eyre-id=@ta payload=simple-payload:http]
  ^-  (quip card _state)
  [(give-simple-payload:app eyre-id payload) state]
::
::  Toil v7 exposes the noun prompt and /turns protocol. Discovery is
::  local and read-only; it never registers a provider or changes a default.
++  toil-ready
  ^-  ?
  =/  base=path  [(scot %p our.bol) %toil (scot %da now.bol) ~]
  ?.  =(`%.y (mole |.(.^(? %gu (weld base `path`~[%$])))))  %.n
  =/  read-json
    |=  suffix=path
    ^-  (unit json)
    (mole |.((need ((soft json) .^(* %gx (weld base suffix))))))
  =/  info  (read-json /contract/json)
  ?~  info  %.n
  ?.  =(`7 (get-number:net u.info 'contract_version'))  %.n
  =/  rows  (read-json /providers/json)
  ?.  ?=([~ %a *] rows)  %.n
  %+  lien  p.u.rows
  |=  row=json
  ?&  =(`[%b %.y] (get:net row 'active'))
      =(`[%b %.n] (get:net row 'sign_in_again'))
  ==
::
++  generation-model
  |=  id=@tas
  ^-  (unit assistant-model)
  ?.  =(%toil id)  (~(get by models.state) id)
  ?:(toil-ready `toil-model ~)
::
++  same-model
  |=  [a=assistant-model b=assistant-model]
  ^-  ?
  =(a(origin '', registered-at 0) b(origin '', registered-at 0))
::
++  render-page
  |=  [page=page:index notice=(unit @t) reviews=(list review)]
  ^-  simple-payload:http
  =/  picker=(unit picker-data:index)
    ?.  ?=(%stack-browse -.page)  ~
    (clay-picker desk.page q.page)
  =/  desks=(list @tas)
    ?:(?&(?=(~ fragment) ?=(?(%stack %stack-browse) -.page)) clay-desks ~)
  %-  page-response
  =/  stale=(map @tas ?(%stale %gone))
    ?.  ?=(?(%stack %stack-browse) -.page)  ~
    clay-source-stale
  =/  watched=(set @tas)
    ?.  ?=(%inbox -.page)  ~
    %-  ~(rep by sup.bol)
    |=  [[* who=ship feed=path] names=(set @tas)]
    ?.  ?=([%stack @ ~] feed)  names
    ?.  (~(has by stacks.state) i.t.feed)  names
    (~(put in names) i.t.feed)
  =/  disconnected=(set [@p @tas])
    ?.  ?=(?(%subscriptions %stack %stack-browse) -.page)  ~
    %-  ~(rep by stack-subs.state)
    |=  [[[who=@p name=@tas] *] missing=(set [@p @tas])]
    =/  =wire  /import/(scot %p who)/[name]
    ?:  (~(has by wex.bol) [wire who %seer])  missing
    (~(put in missing) [who name])
  %:  (render-for:index fragment)
    our.bol  now.bol
    watched
    disconnected
    stacks.state
    stack-subs.state
    captures.state
    questions.state
    contexts.state
    evidence.state
    ?:  ?&(?=(?(%review %stack %stack-browse %inbox) -.page) toil-ready)
      (~(put by models.state) %toil toil-model)
    models.state
    changes.state
    redacted-logins
    reviews
    (head-revision reviews)
    page
    notice
    picker
    shared-context.state
    remote-manifests.state
    recent-clay.state
    stale
    desks
    operating.state
    learning.state
    (page-accounts:oa accounts.state now.bol)
    ?&  enabled.rwkv.state
        ?=(^ artifact-url.rwkv.state)
        ?=(^ artifact-hash.rwkv.state)
    ==
  ==
::
::  +page-response: the response that carries a page. htmx takes the body
::  and the title of a response and drops the rest of its head: the
::  scripts and styles every page shares, most of the text of a page. so
::  its responses keep only the title there. a cache must not hand one of
::  those to a tab loading the page, so a page varies on htmx's header.
::  the doctype keeps a browser out of quirks mode.
::
++  page-response
  |=  doc=manx
  ^-  simple-payload:http
  =?  doc  &(htmx-request ?=(^ c.doc))
    =*  head  i.c.doc
    doc(i.c head(c (skim c.head |=(=manx =(%title n.g.manx)))))
  :-  [200 ~[['vary' 'HX-Request'] ['content-type' 'text/html']]]
  `(as-octt:mimes:html (weld "<!doctype html>" (en-xml:html doc)))
::
++  get-arg
  |=  [args=(list [k=@t v=@t]) key=@t]
  ^-  (unit @t)
  ?~  args  ~
  ?:  =(key k.i.args)  `v.i.args
  $(args t.args)
::
++  clay-text-marks
  ^-  (set @ta)
  %-  silt
  ^-  (list @ta)
  :~  %txt  %md  %markdown  %org  %json  %csv  %tsv  %html  %htm  %xml
      %hoon  %js  %mjs  %ts  %tsx  %jsx  %py  %rs  %go  %toml  %yaml  %yml
  ==
::
++  valid-shared-file
  |=  file=acquired-context
  ^-  ?
  ?&  =(%full coverage.file)
      !=('' content.file)
      (lte (met 3 content.file) 131.072)
  ==
::
::  Registration grants access to a path. Both watches read it afresh.
++  read-shared-file
  |=  pax=path
  ^-  (unit acquired-context)
  =/  loc  (spat [(scot %p our.bol) pax])
  =/  loaded=(each acquired-context tang)
    (mule |.((read-clay-context loc %share)))
  ?:  ?=(%| -.loaded)  ~
  ?.  (valid-shared-file p.loaded)  ~
  `p.loaded
::
++  shared-manifest
  ^-  (list manifest-entry)
  %+  murn  ~(tap by shared-context.state)
  |=  [pax=path entry=shared-entry]
  ^-  (unit manifest-entry)
  =/  file  (read-shared-file pax)
  ?~  file  ~
  `[pax label.entry mark.entry (met 3 content.u.file)]
::
++  clay-desk-rev
  |=  dek=@tas
  ^-  @ud
  =/  res=(each * tang)
    %-  mule
    |.(.^(* %cw [(scot %p our.bol) dek (scot %da now.bol) ~]))
  ?:  ?=(%| -.res)  0
  =/  c  ((soft ,[ud=@ud da=@da]) p.res)
  ?~(c 0 ud.u.c)
::
++  clay-source-stale
  ^-  (map @tas ?(%stale %gone))
  =|  out=(map @tas ?(%stale %gone))
  =|  revs=(map @tas @ud)
  =/  rows  ~(tap by contexts.state)
  |-
  ?~  rows  out
  =/  [id=@tas src=context-source]  i.rows
  ?.  &(active.src =(%clay kind.src))
    $(rows t.rows)
  =/  parsed  (parse-clay-locator locator.src)
  ?:  |(?=(~ parsed) !=(our.bol who.u.parsed))
    $(rows t.rows)
  =/  captured  (~(get by context-revs.state) id)
  ?~  captured  $(rows t.rows)
  =/  pax=path
    :*  (scot %p our.bol)
        dek.u.parsed
        (scot %da now.bol)
        rest.u.parsed
    ==
  =/  ark=(each arch tang)  (mule |.(.^(arch %cy pax)))
  ::  a collection has no file at its own node, so it counts as gone
  ::  only when the node holds neither a file nor children.
  ::
  ?:  ?|  ?=(%| -.ark)
          ?&  ?=(~ fil.p.ark)
              =(~ dir.p.ark)
          ==
      ==
    $(rows t.rows, out (~(put by out) id %gone))
  =/  cur=@ud
    ?^  hav=(~(get by revs) dek.u.parsed)  u.hav
    (clay-desk-rev dek.u.parsed)
  =.  revs  (~(put by revs) dek.u.parsed cur)
  ?:  (gth cur u.captured)
    $(rows t.rows, out (~(put by out) id %stale))
  $(rows t.rows)
::
++  clay-desks
  ^-  (list @tas)
  =/  all=(set desk)
    .^((set desk) %cd [(scot %p our.bol) '' (scot %da now.bol) ~])
  (sort ~(tap in all) aor)
::
::  +walk-clay-desk: every text-compatible file in a desk, from a
::  single %ct scry. total counts matches past the collection cap.
::
++  walk-clay-desk
  |=  dek=@tas
  ^-  [total=@ud files=(list path)]
  =/  hits=(each (list path) tang)
    (mule |.((clay-collection-files dek ~)))
  ?:  ?=(%| -.hits)  [0 ~]
  [(lent p.hits) (scag 2.000 p.hits)]
::
++  subseq-match
  |=  [needle=tape hay=tape]
  ^-  ?
  ?~  needle  %.y
  ?~  hay  %.n
  ?:  =(i.needle i.hay)
    $(needle t.needle, hay t.hay)
  $(hay t.hay)
::
++  filter-clay-paths
  |=  [q=@t files=(list path)]
  ^-  (list path)
  ?:  =('' q)  files
  =/  needle=tape  (cass (trip q))
  %+  skim  files
  |=  pax=path
  (subseq-match needle (cass (spud pax)))
::
++  clay-picker
  |=  [desk=@t q=@t]
  ^-  (unit picker-data:index)
  =/  dek  (slaw %tas desk)
  ?~  dek  ~
  ?.  (~(has in (silt clay-desks)) u.dek)  ~
  =/  walked  (walk-clay-desk u.dek)
  `[u.dek total.walked (filter-clay-paths q files.walked)]
::
++  respond-clay-browse
  |=  [eyre-id=@ta args=(list [k=@t v=@t])]
  ^-  (quip card _state)
  =/  dek-arg  (get-arg args 'desk')
  ?~  dek-arg  (respond-payload eyre-id not-found:gen)
  =/  q=@t      (fall (get-arg args 'q') '')
  =/  ret=tape  (trip (fall (get-arg args 'return') ''))
  =/  picker  (clay-picker u.dek-arg q)
  ?~  picker  (respond-payload eyre-id not-found:gen)
  %+  respond-payload  eyre-id
  %-  manx-response:gen
  (clay-results:index our.bol ret u.picker)
::
++  form-got
  |=  [fields=(map @t @t) key=@t]
  ^-  @t
  (fall (~(get by fields) key) '')
::
++  parse-clay-locator
  |=  raw=@t
  ^-  (unit [who=@p dek=@tas rest=path])
  =/  maybe-px=(unit path)  (parse-clay-path raw)
  ?~  maybe-px  ~
  =/  px=path  u.maybe-px
  ?:  |(?=(~ px) !=('~' (end 3 i.px)))
    `[our.bol q.byk.bol px]
  ?.  ?=([@ @ *] px)  ~
  =/  who=(unit @p)  (slaw %p i.px)
  ?~  who  ~
  =/  dek=(unit @tas)  (slaw %tas i.t.px)
  ?~  dek  ~
  `[u.who u.dek t.t.px]
::
++  foreign-clay-locator
  |=  [kind=context-kind locator=@t]
  ^-  (unit [who=@p dek=@tas rest=path])
  ?.  =(%clay kind)  ~
  =/  parsed  (parse-clay-locator locator)
  ?~  parsed  ~
  ?:  =(our.bol who.u.parsed)  ~
  parsed
::
++  shared-fetch-window  ~m2
::
::  +fetch-shared: watch the file a foreign clay locator names on its
::  publisher for .generation of source .id, fenced by a two-minute
::  timer on the same generation
::
++  fetch-shared
  |=  [id=@tas generation=@ud foreign=[who=@p dek=@tas rest=path]]
  ^-  (quip card _state)
  ?.  ?&  ?=(^ rest.foreign)
          (~(has in clay-text-marks) (rear rest.foreign))
      ==
    =/  source  (~(got by contexts.state) id)
    =.  contexts.state  (~(put by contexts.state) id source(status %failed, error 'remote-file-required'))
    (fail-action %blocked %remote-file-required)
  =.  outstanding-keens.state
    (~(put by outstanding-keens.state) id [who.foreign [dek.foreign rest.foreign] now.bol])
  :_  state
  :~  :*  %pass
          [%shared-fetch id (scot %ud generation) ~]
          %agent
          [who.foreign %seer]
          %watch
          [%shared-context %file dek.foreign rest.foreign]
      ==
      :*  %pass
          [%shared-timeout id (scot %ud generation) ~]
          %arvo
          %b
          %wait
          (add now.bol shared-fetch-window)
      ==
  ==
::
++  clay-file-text
  |=  pax=path
  ^-  @t
  =/  value  .^(noun %cx pax)
  ::  Splitting an atom into lines drops NUL bytes immediately before LF.
  ?@  value  value
  (of-wain:format (need ((soft wain) value)))
::
::  +clay-collection-files: every text-mark file under a locator's
::  prefix, sorted. an empty prefix names the whole desk.
::
++  clay-collection-files
  |=  [dek=@tas prefix=path]
  ^-  (list path)
  =/  base=path  [(scot %p our.bol) dek (scot %da now.bol) ~]
  =/  all=(list path)  .^((list path) %ct base)
  %+  sort
    %+  skim  all
    |=  f=path
    ?&  ?=(^ f)
        (~(has in clay-text-marks) (rear `path`f))
        =(prefix (scag (lent prefix) `path`f))
    ==
  aor
::  +clay-manifest-text: a listing of a collection's files. the header
::  names the collection so a model reads the shape without the bodies;
::  attaching an individual file inlines it as its own source.
::
++  clay-manifest-text
  |=  [locator=@t files=(list path) shown=(list path)]
  ^-  @t
  =/  head=tape
    ?:  =((lent files) (lent shown))
      "=== listing {(trip locator)} · {<(lent files)>} files"
    %+  weld  "=== listing {(trip locator)} · "
    "{<(lent shown)>} of {<(lent files)>} files"
  =/  note=tape
    "::  bodies are not inlined; attach a path to read one"
  =/  rows=(list tape)
    %+  weld  ~[head note]
    (turn shown |=(f=path (spud f)))
  (crip (zing (join "\0a" rows)))
::
::  +clay-collection-text: every file under the prefix, concatenated
::  with path headers, or ~ when the total passes the context cap.
::
++  clay-collection-text
  |=  [base=path files=(list path)]
  ^-  (unit @t)
  =|  pieces=wall
  =|  bytes=@ud
  =/  rest=(list path)  files
  |-  ^-  (unit @t)
  ?~  rest
    `(crip (zing (join "\0a\0a" (flop pieces))))
  =/  body=@t  (clay-file-text (weld base `path`i.rest))
  =/  piece=tape  "=== {(spud i.rest)}\0a{(trip body)}"
  =/  grown=@ud  (add bytes (add 2 (lent piece)))
  ?:  (gth grown 131.072)  ~
  $(rest t.rest, pieces [piece pieces], bytes grown)
::
::  +read-clay-context: resolve a clay locator to text. a locator that
::  names a file reads that file. a locator that names a directory or a
::  whole desk concatenates every text-mark file beneath it, and falls
::  back to a listing when those bodies pass the context cap.
::
++  read-clay-context
  |=  [raw=@t purpose=?(%attach %share)]
  ^-  acquired-context
  =/  parsed  (parse-clay-locator raw)
  ?~  parsed  !!
  ?.  =(our.bol who.u.parsed)  !!
  =/  pax=path
    :*  (scot %p who.u.parsed)
        dek.u.parsed
        (scot %da now.bol)
        rest.u.parsed
    ==
  =/  archive=arch  .^(arch %cy pax)
  =/  rev  (clay-desk-rev dek.u.parsed)
  =/  origin=(unit @t)  ?:(=(0 rev) ~ `(scot %ud rev))
  ?^  fil.archive
    [(clay-file-text pax) %full origin]
  ::  A small directory can also have full coverage. Only a file
  ::  belongs on the shared-file watch, even after registration.
  ?:  =(%share purpose)  !!
  =/  base=path
    [(scot %p who.u.parsed) dek.u.parsed (scot %da now.bol) ~]
  =/  found=(list path)
    (clay-collection-files dek.u.parsed rest.u.parsed)
  ?~  found  !!
  ::  widen the list type again: +scag and +join are wet gates and cast
  ::  their product to the sample they were handed.
  ::
  =/  files=(list path)  found
  =/  shown=(list path)  (scag 2.000 files)
  ::  a whole desk is always a listing: real desks run megabytes.
  ::
  ?~  rest.u.parsed
    [(clay-manifest-text raw files shown) %listing origin]
  =/  inlined=(unit @t)  (clay-collection-text base files)
  ?^  inlined  [u.inlined %full origin]
  [(clay-manifest-text raw files shown) %listing origin]
::
++  context-stack
  |=  [owner=@p stak=@tas]
  ^-  (unit stack)
  ?:  =(owner our.bol)
    (~(get by stacks.state) stak)
  (~(get by stack-subs.state) [owner stak])
::
++  context-scope-exists
  |=  scope=context-scope
  ^-  ?
  ?-  -.scope
    %capture  (~(has by captures.state) id.scope)
    %change   (~(has by changes.state) id.scope)
    %stack
      =/  found=(unit stack)  (context-stack owner.scope stack.scope)
      ?~  found  %.n
      ?~  card.scope  %.y
      (~(has by items.u.found) u.card.scope)
  ==
::
++  attach-clay-context
  |=  [id=@tas source=context-source mode=?(%add %refresh)]
  ^-  (quip card _state)
  =/  loaded=(each acquired-context tang)
    (mule |.((read-clay-context locator.source %attach)))
  ?:  ?=(%| -.loaded)
    ?:  =(%refresh mode)  [~ state]
    =.  contexts.state  (~(put by contexts.state) id source(status %failed, error 'clay-unavailable'))
    (fail-action %blocked %clay-unavailable)
  =/  origin  origin-revision.p.loaded
  =.  context-revs.state
    (~(put by context-revs.state) id ?~(origin 0 (slav %ud u.origin)))
  (accept-context source content.p.loaded coverage.p.loaded locator.source origin %clay-text)
::
++  accept-context
  |=  $:  source=context-source
          content=@t
          coverage=evidence-coverage
          final-locator=@t
          origin=(unit @t)
          extraction=@tas
      ==
  ^-  (quip card _state)
  =/  published
    %:  publish-snapshot:ev
      our.bol  now.bol  source  content  coverage  final-locator  origin  extraction  evidence.state
    ==
  =/  next=context-source
    %=  source.published
      status      ?~(error.published %ready %failed)
      error       ?~(error.published '' u.error.published)
      updated-at  now.bol
    ==
  =.  state  state(contexts (~(put by contexts.state) id.next next), evidence store.published)
  ?^  error.published  (fail-action %blocked u.error.published)
  [~ state]
::
++  archive-context-scope
  |=  scope=context-scope
  ^-  _state
  =/  rows  ~(tap by contexts.state)
  |-
  ?~  rows  state
  =/  [id=@tas source=context-source]  i.rows
  ?.  ?&(active.source (scope-applies:ev scope scope.source))
    $(rows t.rows)
  =.  state  (archive-source id source)
  $(rows t.rows)
::
++  deactivate-source
  |=  [id=@tas source=context-source]
  ^-  _state
  =.  contexts.state
    (~(put by contexts.state) id source(active %.n, generation +(generation.source), updated-at now.bol))
  state(outstanding-keens (~(del by outstanding-keens.state) id))
::
++  archive-source
  |=  [id=@tas source=context-source]
  ^-  _state
  =/  before  observation-view
  =.  state  (deactivate-source id source)
  =/  tracker  (agent-tracker our.bol now.bol before observation-view operating.state)
  =.  operating.state  (one:tracker [%context our.bol %root id])
  state
::
::  Publisher facts bypass the command path. A replacement can remove
::  a card without removing its stack or any of the sibling sources.
::
++  archive-removed-sources
  |=  [who=@p name=@tas before=(map [@p @tas] stack) moves=(list card)]
  ^-  (quip card _state)
  =/  old  (~(get by before) [who name])
  ?~  old  [moves state]
  =/  next  (~(get by stack-subs.state) [who name])
  =/  rows  ~(tap by contexts.state)
  |-
  ?~  rows  [moves state]
  =/  [id=@tas source=context-source]  i.rows
  ?.  ?&(active.source (scope-applies:ev [%stack who name ~] scope.source))
    $(rows t.rows)
  ?>  ?=(%stack -.scope.source)
  =/  removed
    ?~  next  %.y
    ?~  card.scope.source  %.n
    ?&  (~(has by items.u.old) u.card.scope.source)
        !(~(has by items.u.next) u.card.scope.source)
    ==
  ?.  removed  $(rows t.rows)
  =/  keen  (~(get by outstanding-keens.state) id)
  =.  state  (archive-source id source)
  =?  moves  ?&(=(%web kind.source) =(%working status.source))
    =/  key=entity-key  [%context our.bol %root id]
    [(cancel-card:net (request-wire key attempt.source)) moves]
  =?  moves  ?&(?=(^ keen) =(%pending status.source))
    [(leave-shared-fetch id generation.source who.u.keen) moves]
  $(rows t.rows)
::
++  scope-source-count
  |=  scope=context-scope
  ^-  @ud
  =/  index  (~(get by context-index.operating.state) scope)
  ?~  index  0
  %-  lent
  %+  skim  ~(tap in keys.u.index)
  |=  key=entity-key
  =/  source  (~(get by contexts.state) id.key)
  ?~  source  %.n
  active.u.source
::
++  complete-selections
  |=  [scope=context-scope selections=(list evidence-selection)]
  ^-  (list evidence-selection)
  ::  Unchecked applicable sources remain explicit exclusions.
  =/  selected=(set @tas)  (silt (turn selections |=(entry=evidence-selection source.entry)))
  =/  omitted=(list evidence-selection)
    %+  murn  ~(tap by contexts.state)
    |=  [id=@tas source=context-source]
    ?.  ?&  active.source
            (scope-applies:ev scope.source scope)
            !(~(has in selected) id)
        ==
      ~
    `[id 0 ~ %.n %.n]
  (weld selections omitted)
::
++  observed-plan-fences
  |=  [ops=(list state-operation) observed=(list entity-precondition)]
  ^-  (unit (list entity-precondition))
  =/  supplied  (malt (turn observed |=(fence=entity-precondition [key.fence fence])))
  =/  required  (capture-preconditions:effects our.bol versions.operating.state ops)
  =/  out=(list entity-precondition)  ~
  |-
  ?~  required  `(flop out)
  =/  fence  i.required
  =/  old  (~(get by supplied) key.fence)
  ?~  old
    ::  New targets may capture a negative fence; never rebase live targets.
    ?:  ?~(seen.fence %.n present.u.seen.fence)  ~
    $(required t.required, out [fence out])
  ?.  ?&  ?|(!content.fence content.u.old)
          ?|(!review.fence review.u.old)
      ==
    ~
  $(required t.required, out [fence(seen seen.u.old) out])
::
++  library-observation
  |=  fence=entity-precondition
  ^-  json
  =/  key  key.fence
  =/  base  (precondition-json:effects fence)
  ?.  ?~(seen.fence %.n present.u.seen.fence)  base
  =/  parent  (~(get by stacks.state) ?:(=(%stack kind.key) id.key scope.key))
  ?~  parent  base
  =/  detail
    ?:  =(%stack kind.key)
      (pairs:enjs:format ~[['title' s+(stack-title u.parent)]])
    =/  card  (~(get by items.u.parent) id.key)
    ?~  card  (pairs:enjs:format ~)
    %-  pairs:enjs:format
    :~  ['title' s+title.content.u.card]
        ['front' ?:(content.fence s+(clean-body:effects front.content.u.card) ~)]
        ['back' ?:(content.fence s+(clean-body:effects back.content.u.card) ~)]
    ==
  (merge-json:reader base detail)
::
::  +prompt-tokens: lowercase words of at least three letters, for the
::  deterministic relevance ranking of library observations.
::
++  prompt-tokens
  |=  text=@t
  ^-  (set @t)
  =/  tap  (cass (trip text))
  =/  out=(set @t)  ~
  =/  word=tape  ~
  |-
  ?~  tap
    ?:  (gte (lent word) 3)  (~(put in out) (crip (flop word)))
    out
  ?:  ?|(&((gte i.tap 'a') (lte i.tap 'z')) &((gte i.tap '0') (lte i.tap '9')))
    $(tap t.tap, word [i.tap word])
  =?  out  (gte (lent word) 3)  (~(put in out) (crip (flop word)))
  $(tap t.tap, word ~)
::
++  overlap-score
  |=  [words=(set @t) text=@t]
  ^-  @ud
  =/  found  (prompt-tokens text)
  ~(wyt in (~(int in words) found))
::
+$  library-gaps  [rows=(list json) used=@ud extra=(map @tas @ud)]
::
::  Keep up to 4 KiB of individual omission rows, including separators.
::  Count the remaining references by reason instead of growing the
::  provider input with the size of the unobserved library.
::
++  omit-library-ref
  |=  [gaps=library-gaps reason=@tas ref=@t]
  ^-  library-gaps
  =/  room  (sub 4.096 used.gaps)
  =/  detail=(unit [row=json cost=@ud])
    ?:  (gte (met 3 ref) room)  ~
    =/  row  (pairs:enjs:format ~[['reason' s+reason] ['ref' s+ref]])
    =/  cost  +((met 3 (en:json:html row)))
    ?:((lte cost room) `[row cost] ~)
  ?^  detail
    gaps(rows [row.u.detail rows.gaps], used (add used.gaps cost.u.detail))
  =/  count  (fall (~(get by extra.gaps) reason) 0)
  gaps(extra (~(put by extra.gaps) reason +(count)))
::
::  +library-selection: the stacks and cards a library plan may observe,
::  chosen deterministically from this ship's own library under the
::  schema-2 limits. remote stacks are read-only and appear as omissions.
::
++  library-selection
  |=  prompt=@t
  ^-  $:  fences=(list entity-precondition)
          omissions=(list json)
          observed=[stacks=@ud cards=@ud]
      ==
  =/  words  (prompt-tokens prompt)
  =/  higher-score
    |=  [a=[score=@ud id=@tas *] b=[score=@ud id=@tas *]]
    ?:  =(score.a score.b)  (aor id.a id.b)
    (gth score.a score.b)
  ::  Keep the scores used for each stack total. Ranking its cards
  ::  then needs no second tokenization of their titles and fronts.
  =/  ranked=(list [score=@ud id=@tas rows=(list [score=@ud name=@tas =item])])
    %+  sort
      %+  turn  ~(tap by stacks.state)
      |=  [id=@tas =stack]
      =/  base  (overlap-score words (stack-title stack))
      =/  cards
        %^  spin  ~(tap by items.stack)  (mul 4 base)
        |=  [row=[name=@tas =item] total=@ud]
        =/  score  (overlap-score words (rap 3 title.content.item.row ' ' front.content.item.row ~))
        [[score row] (add total score)]
      [q.cards id p.cards]
    higher-score
  =/  gaps=library-gaps
    %-  ~(rep by stack-subs.state)
    |=  [[[who=@p id=@tas] *] acc=library-gaps]
    (omit-library-ref acc %remote-read-only (rap 3 (scot %p who) '/' id ~))
  =/  fences=(list entity-precondition)  ~
  =/  stacks=@ud  0
  =/  cards=@ud  0
  =/  bytes=@ud  0
  |-
  ?~  ranked
    =/  summary
      %+  turn  ~(tap by extra.gaps)
      |=  [reason=@tas count=@ud]
      (pairs:enjs:format ~[['reason' s+reason] ['ref' ~] ['count' (numb:enjs:format count)]])
    [(flop fences) (weld (flop rows.gaps) summary) stacks cards]
  =/  id  id.i.ranked
  ?:  (gte stacks 6)
    $(ranked t.ranked, gaps (omit-library-ref gaps %stack-limit id))
  =/  stack-key=entity-key  [%stack our.bol %root id]
  =.  fences  [[stack-key (~(get by versions.operating.state) stack-key) %.y %.n] fences]
  =.  stacks  +(stacks)
  =/  card-rows  (sort rows.i.ranked higher-score)
  =/  taken=@ud  0
  |-
  ?~  card-rows  ^$(ranked t.ranked)
  =/  [card-score=@ud name=@tas =item]  i.card-rows
  =/  ref  (rap 3 id '/' name ~)
  ?:  ?|((gte taken 8) (gte cards 24))
    $(card-rows t.card-rows, gaps (omit-library-ref gaps %card-limit ref))
  =/  cost  (add 96 (add (met 3 title.content.item) (add (met 3 front.content.item) (met 3 back.content.item))))
  ?:  (gth (add bytes cost) 98.304)
    $(card-rows t.card-rows, gaps (omit-library-ref gaps %byte-limit ref))
  =/  card-key=entity-key  [%card our.bol id name]
  ::  Delete and queue need both revisions. A stack observation does
  ::  not cover its omitted cards, so only cards get a review fence.
  %=  $
    card-rows  t.card-rows
    fences     [[card-key (~(get by versions.operating.state) card-key) %.y %.y] fences]
    taken      +(taken)
    cards      +(cards)
    bytes      (add bytes cost)
  ==
::
::  +freeze-change-packet: the ship authors the library observation and
::  freezes the provider packet for a change request before dispatch.
::
++  freeze-change-packet
  |=  [id=@tas attempt=@ud]
  ^-  (quip card _state)
  =/  request  (~(got by changes.state) id)
  =/  key=entity-key  [%change our.bol %root id]
  =/  selection=[fences=(list entity-precondition) omissions=(list json) observed=[stacks=@ud cards=@ud]]
    ?:  =(%desk target.request)  [~ ~ 0 0]
    (library-selection prompt.request)
  =/  observations  fences.selection
  =/  stack-index
    (fall (~(get by read-indexes.operating.state) [%stack `our.bol ~ ~ ~]) *agent-read-index)
  =/  card-index
    (fall (~(get by read-indexes.operating.state) [%card `our.bol ~ ~ ~]) *agent-read-index)
  =/  full=?
    ?:  =(%desk target.request)  %.y
    ?&(=(total.stack-index stacks.observed.selection) =(total.card-index cards.observed.selection))
  =/  coverage=json
    ?:  =(%desk target.request)  ~
    %-  pairs:enjs:format
    :~  ['scope' s+'local-library']
        ['owner' s+(scot %p our.bol)]
        ['complete' b+full]
        ['stack_count' (numb:enjs:format total.stack-index)]
        ['observed_stack_count' (numb:enjs:format stacks.observed.selection)]
        ['unobserved_stack_count' (numb:enjs:format (sub total.stack-index (min total.stack-index stacks.observed.selection)))]
        ['card_count' (numb:enjs:format total.card-index)]
        ['observed_card_count' (numb:enjs:format cards.observed.selection)]
        ['unobserved_card_count' (numb:enjs:format (sub total.card-index (min total.card-index cards.observed.selection)))]
    ==
  =/  front
    %-  en:json:html
    %-  pairs:enjs:format
    :~  ['observations' [%a (turn observations library-observation)]]
        ['source_coverage' coverage]
        ['omissions' [%a omissions.selection]]
    ==
  ?:  (gth (met 3 front) 131.072)  (fail-action %budget-exhausted %observation-byte-limit)
  =/  selections=(list evidence-selection)
    %+  murn  ~(tap by contexts.state)
    |=  [source-id=@tas source=context-source]
    ?.  ?&(active.source =([%change id] scope.source))  ~
    `[source-id 0 ~ %.y %.y]
  =/  req=packet-request
    %*  .  *packet-request
      work           key
      attempt        attempt
      scope          [%change id]
      profile        profile.request
      mode           target.request
      objective      prompt.request
      front          front
      selections     (complete-selections [%change id] selections)
      max-bytes      131.072
      excerpt-bytes  24.000
    ==
  =/  built  (build-packet:ev our.bol now.bol req contexts.state evidence.state)
  =.  evidence.state  store.built
  =/  retained=(unit @ux)
    ?:((~(has by packets.evidence.state) id.packet.built) `id.packet.built ~)
  =.  changes.state
    (~(put by changes.state) id request(packet retained, scope-preconditions observations, updated-at now.bol))
  ?^  blocked.packet.built  (fail-action %blocked u.blocked.packet.built)
  [~ state]
::
++  settle-proposal
  |=  [capture-id=@tas proposal-id=@tas session=capture]
  ^-  _state
  =.  proposals.session  (~(del by proposals.session) proposal-id)
  =.  status.session  ?:(=(~ proposals.session) %complete %open)
  state(captures (~(put by captures.state) capture-id session))
::
++  store-answer
  |=  [question=card-question response=@t usage=(unit @ud) bytes=@ud]
  ^-  _state
  =.  question  question(status %answered, response response, updated-at now.bol)
  =.  questions.state  (~(put by questions.state) id.question question)
  (record-usage [%question our.bol %root id.question] usage citations.question bytes)
::
::  A gateway failure can stand for a lost reply. Keep the original
::  public reason while distinguishing it from an ordinary 503.
++  provider-failure
  |=  reason=@tas
  ^-  [status=operation-status reason=@tas]
  ?:  =(%gateway-failure reason)  [%outcome-unknown %provider-unavailable]
  ?:  ?=(?(%timeout %unreachable %output-limit %outcome-unknown) reason)
    [%outcome-unknown reason]
  [%blocked reason]
::
++  block-question
  |=  [question=card-question reason=@tas]
  ^-  (quip card _state)
  =/  failure  (provider-failure reason)
  =.  question
    question(status %failed, response reason.failure, updated-at now.bol)
  =.  questions.state  (~(put by questions.state) id.question question)
  (fail-action failure)
::
++  prepare-question
  |=  $:  question=card-question
          selections=(list evidence-selection)
          max-bytes=@ud
          excerpt-bytes=@ud
          attempt=@ud
      ==
  ^-  (quip card _state)
  =/  found  (context-stack owner.question stack.question)
  ?~  found  (block-question question %subject-not-found)
  =/  current  (~(get by items.u.found) card.question)
  ?~  current  (block-question question %subject-not-found)
  =/  key=entity-key  [%card owner.question stack.question card.question]
  =/  version  (~(get by versions.operating.state) key)
  ?~  version  (block-question question %subject-version-unavailable)
  =/  profile  (generation-model id.profile.question)
  ?~  profile  (block-question question %model-unavailable)
  ?.  (same-model u.profile profile.question)
    (block-question question %model-unavailable)
  =.  question
    %=  question
      title         title.content.u.current
      front         front.content.u.current
      back          back.content.u.current
      response      ''
      citations     ~
      result-title  ''
      result-front  ''
      result-back   ''
      updated-at    now.bol
    ==
  =/  request=packet-request
    %*  .  *packet-request
      work           [%question our.bol %root id.question]
      attempt        attempt
      scope          [%stack owner.question stack.question `card.question]
      subject        `[key u.version]
      profile        profile.question
      mode           mode.question
      objective      prompt.question
      title          title.question
      front          (clean-body:effects front.question)
      back           (clean-body:effects back.question)
      selections     (complete-selections [%stack owner.question stack.question `card.question] selections)
      max-bytes      max-bytes
      excerpt-bytes  excerpt-bytes
    ==
  =/  built  (build-packet:ev our.bol now.bol request contexts.state evidence.state)
  =.  evidence.state  store.built
  =.  packet.question
    ?:  (~(has by packets.evidence.state) id.packet.built)  `id.packet.built
    ~
  ?^  blocked.packet.built
    (block-question question u.blocked.packet.built)
  =.  status.question  %pending
  =/  reusable
    ?.  =(%ask mode.question)  ~
    (find-reusable:memory packet.built contexts.state evidence.state versions.operating.state learning.state)
  =?  question  ?=(^ reusable)
    question(status %answered, response text.u.reusable, citations citations.u.reusable)
  =?  reuse-count.learning.state  ?=(^ reusable)  +(reuse-count.learning.state)
  [~ state(questions (~(put by questions.state) id.question question))]
::
++  question-packet
  |=  question=card-question
  ^-  (unit context-packet)
  ?~  packet.question  ~
  (~(get by packets.evidence.state) u.packet.question)
::
++  question-input-error
  |=  question=card-question
  ^-  (unit @tas)
  =/  packet  (question-packet question)
  ?~  packet  `%packet-unavailable
  =/  error  (packet-egress-error:ev u.packet contexts.state evidence.state)
  ?^  error  error
  ?.  =(%edit mode.question)  ~
  (edit-subject-error u.packet)
::
++  edit-subject-error
  |=  packet=context-packet
  ^-  (unit @tas)
  =/  subject  subject.request.packet
  ?~  subject  `%subject-version-unavailable
  =/  current  (~(get by versions.operating.state) key.u.subject)
  ?~  current  `%subject-not-found
  ?.  ?&  present.u.current
          =(incarnation.u.current incarnation.version.u.subject)
          =(content-revision.u.current content-revision.version.u.subject)
      ==
    `%content-conflict
  ~
::
++  question-result-error
  |=  [question=card-question citations=(list evidence-citation)]
  ^-  (unit @tas)
  =/  error  (question-input-error question)
  ?^  error  error
  =/  packet  (need (question-packet question))
  (validate-citations:ev packet citations evidence.state)
::
++  local-operation
  |=  act=action
  ^-  @t
  (scot %uv (shax (jam [epoch.operating.state now.bol receipt-count.operating.state act])))
::
++  fail-action
  |=  [status=operation-status reason=@tas]
  ^-  (quip card _state)
  [~ state(failure.operating `[status reason])]
::
++  trusted-operator
  ^-  ?
  ?&  =(our.bol src.bol)
      ?|  =(/gall/hood sap.bol)
          =(/gall/dojo sap.bol)
          =(/gall/seer sap.bol)
          =(/dill sap.bol)
      ==
  ==
::
++  planner-action
  |=  act=action
  ^-  ?
  ?+  -.act  %.n
    %begin-capture          %.y
    %prepare-capture        %.y
    %stage-card             %.y
    %request-change         ?&(!start.act !=(%toil provider.profile.act))
    %propose-change         %.y
    %add-context-source     %.y
    %refresh-context-source  %.y
    %remove-context-source  %.y
    %rename-context-source  %.y
    %ask-card               ?&(=(%ask mode.act) !=(%toil provider.profile.act))
  ==
::
::  +system-command: dispatch or settle an outbound attempt. only
::  settlement can run without a receipt in an exhausted epoch.
::
++  system-command
  |=  act=action
  ^-  (quip card _state)
  =/  cmd  (make-command epoch.operating.state (local-operation act) act)
  (apply-command(system-authorized %.y, operator-authorized %.y) cmd)
::
++  receipt-fences
  |=  [keys=(list entity-key) versions=(map entity-key entity-version)]
  ^-  (list entity-precondition)
  (turn keys |=(key=entity-key [key (~(get by versions) key) %.y %.y]))
::
::  A whole-stack command can change 1,024 cards and their parent.
::  Plans have a separate 256-entity limit in +validate-plan:effects.
::
++  stack-entity-limit  1.025
::
++  apply-command
  |=  cmd=command
  ^-  (quip card _state)
  ::  Receipts and effects are one event. Replays never enter domain code.
  =/  key  [epoch.cmd operation.cmd]
  ?:  (~(has by receipts.operating.state) key)  [~ state]
  ?.  =(epoch.cmd epoch.operating.state)  [~ state]
  ?.  ?&(!=('' operation.cmd) (bounded-text:ev operation.cmd 128))
    [~ state]
  ?:  ?&  (gte receipt-count.operating.state 4.096)
          !?=(%retire-operation-epoch -.payload.cmd)
          ?|(!system-authorized ?=(%dispatch-work -.payload.cmd))
      ==
    [~ state]
  =.  operating.state  operating.state(changed ~, failure ~)
  =/  original  state
  =/  receipt=operation-receipt
    %*  .  *operation-receipt
      epoch       epoch.cmd
      id          operation.cmd
      digest      digest.cmd
      submission  submission.cmd
      action      -.payload.cmd
      status      %invalid
      reason      %invalid-command
      effect      %none
      authority   ?:(system-authorized %system ?:(operator-authorized %operator %planner))
      work        ?~(login-exchange (work-key our.bol payload.cmd) `[%login our.bol %root id.u.login-exchange])
      revision    revision.operating.state
      at          now.bol
    ==
  =/  result=(each (quip card _state) tang)
    ?.  ?&  =(seer-schema-version schema.cmd)
            =(digest.cmd (payload-digest form-fence payload.cmd))
        ==
      [%& (fail-action %invalid %invalid-command)]
    ?:  ?&(!system-authorized (system-action payload.cmd))
      [%& (fail-action %unauthorized %system-action-required)]
    ?.  ?|(operator-authorized (planner-action payload.cmd))
      [%& (fail-action %unauthorized %operator-entrypoint-required)]
    %-  mule
    |.  (poke-seer-action payload.cmd)
  =/  moves=(list card)  ~
  ?:  ?=(%| -.result)
    =.  receipt  receipt(reason %action-trapped)
    (retain-receipt receipt moves)
  =.  moves  -.p.result
  =.  state  +.p.result
  =/  job=(unit work-record)
    ?~  work.receipt  ~
    (~(get by jobs.operating.state) u.work.receipt)
  ::  leave room for a new attempt's dispatch and results. a provider
  ::  result can need a fallback failure. login includes the challenge
  ::  or code, account import, completion, possible renewal and catalog.
  =/  needed=@ud
    ?:  ?|(system-authorized ?=(^ failure.operating.state))  0
    ?:  ?=(?(%import-account %refresh-catalog) -.payload.cmd)  2
    ?~  work.receipt  0
    ?~  job  0
    =/  key  u.work.receipt
    ?.  ?&(=(%queued execution.u.job) (~(has in changed.operating.state) key))  0
    ?+  kind.key  0
      %question  3
      %change    3
      %login     6
      %context
        ?.  ?=(?(%add-context-source %refresh-context-source %retry-context-source) -.payload.cmd)  0
        =/  src  (~(get by contexts.state) id.key)
        ?:(?&(?=(^ src) =(%web kind.u.src)) 2 0)
    ==
  ?:  ?&(!=(0 needed) (gte (add receipt-count.operating.state needed) 4.096))
    =.  state  original
    (retain-receipt receipt(status %budget-exhausted, reason %receipt-limit) ~)
  =/  keys  ~(tap in changed.operating.state)
  =/  limit
    ?:  ?=(?(%new-stack %import-file %copy-stack %delete-stack %review-stack) -.payload.cmd)
      stack-entity-limit
    256
  ::  followed snapshots have no size limit. keep all removal fences on leave.
  ?:  ?&  (gth (lent keys) limit)
          !?&(?=(%delete-stack -.payload.cmd) !=(our.bol who.payload.cmd))
          !?=(?(%archive-orphan-contexts %collect-retained %purge-evidence %import-account %clear-account %retire-operation-epoch) -.payload.cmd)
      ==
    =.  state  original
    (retain-receipt receipt(status %budget-exhausted, reason %affected-limit) ~)
  =.  pending-show.state  (retain-shows keys)
  ::  Leave abandoned file watches on the original generation, and
  ::  cancel archived web fetches before +flush reuses their slots.
  =?  moves  !=(contexts.original contexts.state)
    %+  weld
      %+  murn  keys
      |=  key=entity-key
      ^-  (unit card)
      ?.  =(%context kind.key)  ~
      =/  old  (~(get by contexts.original) id.key)
      ?~  old  ~
      ?.  active.u.old  ~
      ?:  ?&(=(%clay kind.u.old) =(%pending status.u.old))
        =/  keen  (~(get by outstanding-keens.original) id.key)
        ?~  keen  ~
        ?:  (~(has by outstanding-keens.state) id.key)  ~
        `(leave-shared-fetch id.key generation.u.old who.u.keen)
      ?.  ?&(=(%web kind.u.old) =(%working status.u.old))  ~
      =/  next  (~(get by contexts.state) id.key)
      ?:  ?&(?=(^ next) active.u.next)  ~
      `(cancel-card:net (request-wire key attempt.u.old))
    moves
  =^  moves  state
    ?.  ?=(%purge-evidence -.payload.cmd)  [moves state]
    (cancel-purged original keys moves)
  =/  failure  failure.operating.state
  =/  no-change
    ?&  ?=(~ keys)
        ?=(~ moves)
        =(original(operating *agent-state) state(operating *agent-state))
        ::  An already queued card or stack still succeeds without facts.
        !?=(?(%retire-operation-epoch %raise-item %review-stack) -.payload.cmd)
    ==
  =?  failure  ?&(?=(~ failure) no-change)
    ?:  ?=(?(%archive-orphan-contexts %collect-retained %set-context-egress %update-review %replace-assistant-models %refresh-catalog %clear-account %cancel-work) -.payload.cmd)
      ~
    `[%blocked %action-not-applicable]
  =.  receipt
    %=  receipt
      status    ?~(failure %ok status.u.failure)
      reason    ?~(failure ?:(no-change %no-change %ok) reason.u.failure)
      before    (receipt-fences keys versions.operating.original)
      after     (receipt-fences keys versions.operating.state)
      revision  revision.operating.state
      effect
        ?:  ?=([~ %outcome-unknown *] failure)  %unknown
        ?:  ?&  ?=(%cancel-work -.payload.cmd)
                ?=(?(%question %change) kind.work.payload.cmd)
                ?=(~ failure)
                ?=(^ job)
                =(%unknown effect.u.job)
                =(%running execution:(~(got by jobs.operating.original) work.payload.cmd))
            ==
          %unknown
        ?:  (lien keys |=(key=entity-key ?=(?(%card %stack) kind.key)))  %committed
        ?:  ?=(?(%stage-card %propose-change %finish-change) -.payload.cmd)  ?~(failure %staged %none)
        %none
    ==
  =?  attempt.receipt  ?=(^ job)  `attempt.u.job
  =?  plan.receipt  ?=(%apply-change -.payload.cmd)  `digest.payload.cmd
  =?  plan.receipt  ?=(%approve-proposal -.payload.cmd)  `digest.payload.cmd
  (retain-receipt receipt moves)
::
++  retain-receipt
  |=  [receipt=operation-receipt moves=(list card)]
  ^-  (quip card _state)
  ::  other commands can consume the remaining slots after dispatch.
  ::  keep the fenced result and its cards without evicting a receipt.
  ?:  (gte receipt-count.operating.state 4.096)
    [moves state(changed.operating ~, failure.operating ~)]
  =.  operating.state
    %=  operating.state
      receipts       (~(put by receipts.operating.state) [epoch.receipt id.receipt] receipt)
      receipt-count  +(receipt-count.operating.state)
      changed        ~
      failure        ~
    ==
  [moves state]
::
++  change-preview
  |=  id=@tas
  ^-  plan-preview
  =/  request  (~(get by changes.state) id)
  ?~  request  [%invalid %not-found 0x0 stacks.state ~ ~]
  (validate-change:effects our.bol now.bol stacks.state versions.operating.state operations.u.request preconditions.u.request id contexts.state)
::
++  commit-preview
  |=  preview=plan-preview
  ^-  (quip card _state)
  =/  before  observation-view
  ::  Commit the exact fully validated candidate, not reconstructed actions.
  =.  stacks.state  candidate.preview
  =/  keys  affected.preview
  =/  parents=(set @tas)  ~
  =.  state
    |-
    ?~  keys  state
    =/  key  i.keys
    =/  tracker  (agent-tracker our.bol now.bol before observation-view operating.state)
    =.  operating.state
      ?:  =(%card kind.key)  (card:tracker our.bol scope.key id.key)
      (one:tracker key)
    ?.  =(%card kind.key)
      =?  state  !(~(has by stacks.state) id.key)
        (archive-context-scope [%stack our.bol id.key ~])
      $(keys t.keys)
    =/  parent  (~(get by stacks.state) scope.key)
    ?:  ?~(parent %.y !(~(has by items.u.parent) id.key))
      =.  provenance.state  (~(del by provenance.state) [scope.key id.key])
      =.  state  (archive-context-scope [%stack our.bol scope.key `id.key])
      $(keys t.keys)
    $(keys t.keys)
  =.  parents
    %-  silt
    (turn affected.preview |=(key=entity-key ?:(=(%stack kind.key) id.key scope.key)))
  =<  abet
  =/  rows  ~(tap in parents)
  |-
  ?~  rows  update-review
  =/  current  (~(get by stacks.state) i.rows)
  =.  ..emit
    ?~  current  (emit-primary [%delete-stack our.bol i.rows])
    =/  delta=primary-delta  [%update-stack our.bol u.current]
    ::  Queue-only changes are private, just as in +review-stack.
    =/  old  (~(get by stacks.data.before) i.rows)
    ?:  ?&(?=(^ old) =(u.old(review-items review-items.u.current) u.current))
      (emit-local delta)
    (emit-primary delta)
  $(rows t.rows)
::
++  index-learning
  |=  before=agent-view
  ^-  learning-state
  =/  keys  ~(tap in changed.operating.state)
  =/  store  learning.state
  |-
  ?~  keys  store
  =/  key  i.keys
  ?.  ?&(=(our.bol owner.key) =(%card kind.key))  $(keys t.keys)
  =/  previous  (~(get by stacks.data.before) scope.key)
  =/  current  (~(get by stacks.state) scope.key)
  =.  store
    %:  index-card:memory  key
      ?~(previous ~ (~(get by items.u.previous) id.key))
      ?~(current ~ (~(get by items.u.current) id.key))
      store
    ==
  $(keys t.keys)
::
++  grade
  |=  value=@t
  ^-  recall-grade
  ::  the four grades the review forms send; any other value fails the
  ::  form rather than grade the card as one it does not name
  ::
  ~|  [%unknown-grade value]
  (need ((soft recall-grade) (slav %tas value)))
::
::  +form-answer: the answer a review grade form names
::
++  form-answer
  |=  fields=(map @t @t)
  ^-  action
  :*  %answered-item
      (slav %p (form-got fields 'owner'))
      (slug-reference (form-got fields 'stack'))
      (slug-reference (form-got fields 'item'))
      (grade (form-got fields 'answer'))
  ==
::
++  poke-seer-action
  |=  act=action
  ^-  (quip card _state)
  =/  before  observation-view
  =^  moves  state  (apply-seer-action act)
  ::  the nested new-stack already tracked and indexed the imported rows.
  ?:  ?=(%import-file -.act)  [moves state]
  =.  operating.state
    (track-agent-state our.bol now.bol act before observation-view operating.state)
  ::  Tracking the approval stamps the card with its provenance. Pin
  ::  that final revision, not the intermediate one from commit-preview.
  =?  provenance.state  ?=(?(%apply-change %approve-proposal) -.act)
    =/  keys  ~(tap in changed.operating.state)
    =/  origins  provenance.state
    |-
    ?~  keys  origins
    =/  key  i.keys
    ?.  ?&(=(%card kind.key) =(our.bol owner.key))  $(keys t.keys)
    =/  ref  [scope.key id.key]
    =/  origin  (~(get by origins) ref)
    ?:  =(origin (~(get by provenance.data.before) ref))  $(keys t.keys)
    ?~  origin  $(keys t.keys)
    =.  revision.u.origin  (~(get by versions.operating.state) key)
    $(keys t.keys, origins (~(put by origins) ref u.origin))
  =.  learning.state  (index-learning before)
  [moves state]
::
++  apply-seer-action
  |=  act=action
  ^-  (quip card _state)
  ?-  -.act
      %new-stack
    ?:  (~(has by stacks) name.act)  (fail-action %conflict %stack-id-in-use)
    ?.  (item-names-match items.act)  (fail-action %invalid %card-name-mismatch)
    ::
    =/  conf=stack-info
      :*  our.bol
          title.act
          name.act
          =edit-config
          now.bol
          now.bol
      ==
    =<  abet
    ~(add-stack stack-emit (create-stack:effects conf items.act))
      %new-item
    =/  existing  (~(get by stacks.state) stak.act)
    ?:  ?~(existing %.n (~(has by items.u.existing) name.act))
      (fail-action %conflict %card-id-in-use)
    =/  new-item=item  (create-item:effects src.bol now.bol act)
    ::  the card also takes the review slot under its name, and the queue
    ::  reads a slot as [author stack name] (+sm2-reviews). a slot it
    ::  reads as another card keeps that card, and the name is in use
    ::
    =/  slot=(unit item)
      ?~(existing ~ (~(get by review-items.u.existing) name.act))
    ?:  ?&  ?=(^ slot)
            !=([author.content.u.slot name.u.slot] [author.content.new-item name.new-item])
        ==
      (fail-action %conflict %card-id-in-use)
    =<  abet
    ?~  existing
      =/  sub=(unit stack)
        (~(get by stack-subs) [stack-owner.act stak.act])
      ?~  sub
        this
      ?>  ?=(%.y -.info.u.sub)
      ::  +create-stack names the stack after the file its info names,
      ::  and a followed stack's info can name a file other than the name
      ::  we follow it under. our stack of that name would be replaced,
      ::  review slots and all, so ours takes .stak, the name asked for
      ::
      =/  =stack-info  +.info.u.sub
      %~  add-stack  stack-emit
      %+  create-stack:effects  stack-info(owner our.bol, filename stak.act)
      (my [[name.act new-item] ~])
    %.  new-item
    %~  add-item  stack-emit  u.existing
    ::
      %delete-stack
    ?.  (form-version-current [%stack who.act %root stak.act])  (fail-action %conflict %stale-form)
    =/  stack-to-delete  (context-stack who.act stak.act)
    ?~  stack-to-delete  (fail-action %blocked %missing-stack)
    =.  state  (archive-context-scope [%stack who.act stak.act ~])
    ::  our stack's cards take their provenance with them, as a deleted
    ::  card does; a followed stack of the same name has none of ours
    ::
    =?  provenance.state  =(our.bol who.act)
      %-  malt
      %+  skip  ~(tap by provenance.state)
      |=([[stack=@tas card=@tas] *] =(stack stak.act))
    =<  abet
    (~(delete-stack stack-emit u.stack-to-delete) who.act)
      %delete-item
    ?.  (form-version-current [%card our.bol stak.act item.act])  (fail-action %conflict %stale-form)
    =/  parent  (~(get by stacks) stak.act)
    ?~  parent  (fail-action %blocked %missing-stack)
    ?.  (~(has by items.u.parent) item.act)
      (fail-action %blocked %missing-card)
    =.  provenance.state
      (~(del by provenance.state) [stak.act item.act])
    =.  state  (archive-context-scope [%stack our.bol stak.act `item.act])
    =<  abet
    %.  item.act
    ~(delete-item stack-emit u.parent)
      %edit-stack
    =/  =stack  (~(got by stacks) name.act)
    ?>  ?=(%.y -.info.stack)
    =/  =stack-info  p.info.stack
    =<  abet
    %~  update-stack  stack-emit
    %=    stack
        info
      [%.y stack-info(title title.act, last-modified now.bol)]
        last-update
      now.bol
    ==
    ::
      %review-stack
    ?>  =(our.bol who.act)
    =/  stack  (~(got by stacks) stak.act)
    =<  abet
    (~(queue-items stack-emit stack) items.stack)
    ::
      %edit-item
    ?.  =(our.bol who.act)  (fail-action %unauthorized %wrong-owner)
    =/  stack  (~(got by stacks) stak.act)
    =/  item=item  (~(got by items.stack) name.act)
    ?.  =(name.act name.item)  (fail-action %conflict %card-name-mismatch)
    =/  next  (edit-item:effects src.bol now.bol item title.act front.act back.act)
    =<  abet
    %.  next
    %~  edit-item  stack-emit  stack
      %raise-item
    ?.  =(our.bol who.act)  (fail-action %unauthorized %wrong-owner)
    =/  stack  (~(got by stacks) stak.act)
    =/  =item  (~(got by items.stack) item.act)
    ?.  =(item.act name.item)  (fail-action %conflict %card-name-mismatch)
    =<  abet
    %.  item
    %~  add-review-item  stack-emit  stack
      %copy-stack
    =/  their-stack  (~(get by stack-subs) [owner.act stak.act])
    ?~  their-stack  (fail-action %blocked %missing-stack)
    ?.  (item-names-match items.u.their-stack)  (fail-action %invalid %card-name-mismatch)
    =<  abet
    =.  ..emit  (~(copy-stack stack-emit u.their-stack) keep-learned.act)
    update-review
      %answered-item
    ::  a refused answer changes nothing, so check first
    ::
    =/  refusal  (answer-refusal [owner.act stak.act item.act])
    ?^  refusal  (fail-action %conflict u.refusal)
    =/  is-owner=?  =(our.bol owner.act)
    =/  stk  (need (context-stack owner.act stak.act))
    =/  =item  (~(got by items.stk) item.act)
    ::  run the copy under the answer's receipt before recording the grade
    ::
    =^  moves  state
      ?:  is-owner  [~ state]
      =/  new-act=action
        :*  %new-item
            owner.act
            our.bol
            stak.act
            name.item
            title.content.item
            [read=*rule:clay write=*rule:clay]
            front.content.item
            back.content.item
        ==
      (poke-seer-action new-act)
    ?^  failure.operating.state  [~ state]
    =/  rkey=card-key  [owner.act stak.act item.act]
    =/  kind=review-kind
      ?.  =(0 box.learn.item)  %review
      ?~(last-review.item %learn %relearn)
    =/  shown-at=@da
      (min now.bol (fall (~(get by pending-show.state) rkey) now.bol))
    =.  review-log.state
      %^  put:revlog-on  review-log.state  next-review-id.state
      :*  next-review-id.state  rkey  answer.act  kind
          shown-at  now.bol  stak.act  %default
      ==
    =.  next-review-id.state  +(next-review-id.state)
    =.  pending-show.state  (~(del by pending-show.state) rkey)
    =?  learning.state  is-owner
      =/  key=entity-key  [%card our.bol stak.act item.act]
      =/  version  (~(get by versions.operating.state) key)
      ?~  version  learning.state
      (record-grade:memory our.bol now.bol key u.version answer.act learning.state)
    ?.  is-owner  [moves state]
    =<  abet
    %.  [item answer.act]
    %~  update-learn  stack-emit  stk
      %update-review
    =<  abet  update-review
      %set-rwkv-config
    =*  cfg  config.act
    ?.  ?&  (in-unit-interval target.cfg)
            (lte min-daily.cfg max-daily.cfg)
            ?~(artifact-hash.cfg & (lte (met 3 u.artifact-hash.cfg) 32))
        ==
      (fail-action %invalid %invalid-rwkv-config)
    ::  scores belong to one artifact; a new url or hash drops them
    ::
    =?  predictions.state
        ?|  !=(artifact-url.cfg artifact-url.rwkv.state)
            !=(artifact-hash.cfg artifact-hash.rwkv.state)
        ==
      ~
    =.  rwkv.state  cfg
    =<  abet  update-review
      %rwkv-predictions
    ?.  (levy ~(val by r.act) in-unit-interval)
      (fail-action %invalid %invalid-predictions)
    =/  live  live-revlog
    ?.  =(`head.act (live-head live))
      (fail-action %conflict %stale-predictions)
    ?.  =(`artifact.act artifact-hash.rwkv.state)
      (fail-action %conflict %stale-artifact)
    =/  keys  (silt (turn live |=([id=@ud ev=review-event] key.ev)))
    ?.  =(keys ~(key by r.act))
      (fail-action %conflict %replay-mismatch)
    ::  older loaders and direct commands have no query time
    =/  query=(unit @da)
      ?~  form-fence  `now.bol
      ::  a safe integer from the loader has at most 16 decimal digits
      ?:  (gth (met 3 u.form-fence) 16)  ~
      =/  ms  (rush u.form-fence (bass 10 (plus dit)))
      ?~  ms  ~
      ::  use the scry's rounding to the nearest millisecond
      ?:  (gth u.ms (unm:chrono:userlib now.bol))  ~
      `(add ~1970.1.1 (div (mul u.ms ~s1) 1.000))
    ?~  query  (fail-action %invalid %invalid-predictions)
    =/  at  u.query
    =/  pred  predictions.state
    ?:  ?|  (gte now.bol (add at rwkv-max-age))
            ?&  ?=(^ pred)
                =(head.act head.u.pred)
                =(artifact.act artifact.u.pred)
                (lth at computed-at.u.pred)
            ==
        ==
      (fail-action %conflict %stale-predictions)
    =.  predictions.state  `[head.act artifact.act at r.act]
    =.  ..emit  (emit (prediction-wait at))
    =<  abet  update-review
      %import
    ?:  =(who.act our.bol)  (fail-action %invalid %invalid-stack)
    =/  =wire  /import/(scot %p who.act)/[stack.act]
    ::  Gall tracks pending watches too. A cached stack alone does
    ::  not mean a watch is still live after a refused re-watch.
    ?:  (~(has by wex.bol) [wire who.act %seer])
      (fail-action %blocked %action-not-applicable)
    :_  state
    [%pass wire %agent [who.act %seer] %watch /stack/[stack.act]]~
      %import-file
    (import-from-file path.act)
      %retire-operation-epoch
    =^  moves  state  fence-running
    =.  operating.state
      operating.state(epoch (max now.bol +(epoch.operating.state)), receipts ~, receipt-count 0)
    [moves state]
      %cancel-work
    ?.  =(our.bol owner.work.act)  (fail-action %unauthorized %wrong-owner)
    ?.  (work-form-current work.act)  (fail-action %conflict %stale-form)
    =/  job  (~(get by jobs.operating.state) work.act)
    ?~  job  (fail-action %blocked %work-not-found)
    ::  Captures and proposals await a decision, not a transport.
    ?.  ?=(?(%question %change %context %login) kind.work.act)
      (fail-action %blocked %action-not-applicable)
    ?.  ?=(?(%queued %running %blocked) execution.u.job)
      (fail-action %blocked %work-already-settled)
    =/  running  =(%running execution.u.job)
    =/  cancels  ?:(running (cancel-cards work.act attempt.u.job) ~)
    =^  moves  state  (stop-work work.act %cancelled)
    ::  a provider may already have run a cancelled request; only a fetch
    ::  is known to have had no effect.
    =?  state  ?&(running ?=(?(%question %change) kind.work.act))
      (mark-unknown work.act %cancelled)
    [(weld cancels moves) state]
      %purge-evidence
    (purge-retained snapshots.act)
      %collect-retained
    collect-retained
      %import-account
    ::  Typed operator imports do not pass through +parse-pasted.
    ?.  ?&  (account-fields-valid:oa access.act refresh.act account.act scopes.act)
            ?|  system-authorized
                !(wrong-provider:oa provider.act access.act account:(jwt-account:oa access.act))
            ==
        ==
      (fail-action %invalid %invalid-account)
    ::  a new sign-in fences any renewal of the slot it replaces: the
    ::  serial keeps counting so a late rotation can never match.
    =/  previous  (~(get by accounts.state) provider.act)
    =^  cancels  state  (cancel-account-requests provider.act previous (account-usable provider.act))
    =/  slot=provider-account
      :*  method.act
          access.act
          ?:(=(%api-key method.act) '' refresh.act)
          account.act
          ?:(=(%api-key method.act) ~ expires.act)
          scopes.act
          now.bol
          [~ ?~(previous 0 serial.renewal.u.previous) *@da '' %.n]
      ==
    =.  accounts.state  (~(put by accounts.state) provider.act slot)
    =.  catalog-pending.state  (~(put in catalog-pending.state) provider.act)
    ?~  login-exchange  [cancels state]
    ::  The outer account import tracks the login and any fenced work together.
    =^  more  state  $(act [%finish-login id.u.login-exchange attempt.u.login-exchange])
    [(weld cancels more) state]
      %rotate-account
    =/  slot  (~(get by accounts.state) provider.act)
    ?~  slot  (fail-action %blocked %account-missing)
    ?.  ?&(?=(^ active.renewal.u.slot) =(serial.act serial.u.active.renewal.u.slot))
      (fail-action %blocked %attempt-fenced)
    ?.  (account-fields-valid:oa access.act refresh.act '' '')
      (fail-action %invalid %invalid-account)
    ::  The provider may have retired the previous refresh token even
    ::  when the access grant arrived too late or expires too soon.
    =/  late  (gte now.bol deadline.u.active.renewal.u.slot)
    =?  refresh.u.slot  !=('' refresh.act)  refresh.act
    ?:  ?|(late ?~(expires.act %.y (lte u.expires.act (add now.bol renewal-margin:oa))))
      =.  accounts.state  (~(put by accounts.state) provider.act u.slot)
      $(act [%fail-renewal provider.act serial.act ?:(late %renewal-timeout %renewal-failed) %.n])
    =/  next=provider-account
      %=  u.slot
        access       access.act
        expires      expires.act
        observed-at  now.bol
        renewal      [~ serial.renewal.u.slot *@da '' %.n]
      ==
    [~ state(accounts (~(put by accounts.state) provider.act next))]
      %fail-renewal
    =/  slot  (~(get by accounts.state) provider.act)
    ?~  slot  (fail-action %blocked %account-missing)
    ?.  ?&(?=(^ active.renewal.u.slot) =(serial.act serial.u.active.renewal.u.slot))
      (fail-action %blocked %attempt-fenced)
    =/  next=provider-account
      %=  u.slot
        renewal  [~ serial.renewal.u.slot (add now.bol renewal-cooldown:oa) (scot %tas message.act) terminal.act]
      ==
    =.  accounts.state  (~(put by accounts.state) provider.act next)
    (fail-action %blocked ?:(terminal.act %renewal-terminal %renewal-cooldown))
      %clear-account
    =/  slot  (~(get by accounts.state) provider.act)
    ?~  slot  [~ state]
    =^  cancels  state  (cancel-account-requests provider.act slot %.n)
    =.  accounts.state  (~(del by accounts.state) provider.act)
    =.  catalog-pending.state  (~(del in catalog-pending.state) provider.act)
    [cancels state]
      %refresh-catalog
    ?.  (~(has by accounts.state) provider.act)  (fail-action %blocked %sign-in-required)
    [~ state(catalog-pending (~(put in catalog-pending.state) provider.act))]
      %dispatch-work
    (dispatch-work work.act)
      %begin-capture
    ?:  (~(has by captures.state) id.act)
      [~ state]
    ?.  ?&  !=('' title.act)
            !=('' goal.act)
            (bounded-text:ev title.act 1.024)
            (bounded-text:ev goal.act 131.072)
            (bounded-text:ev source.act 131.072)
        ==
      (fail-action %invalid %invalid-capture)
    =/  session=capture
      %*  .  *capture
        id          id.act
        title       title.act
        goal        goal.act
        source      source.act
        created-by  created-by.act
        created-at  now.bol
        status      %open
      ==
    =.  captures.state
      (~(put by captures.state) id.act session)
    [~ state]
      %prepare-capture
    =/  session  (~(get by captures.state) id.act)
    ?~  session  (fail-action %blocked %capture-not-found)
    ?.  =(%open status.u.session)  (fail-action %blocked %capture-complete)
    =/  profile  (~(get by models.state) id.profile.act)
    ?~  profile  (fail-action %blocked %model-unavailable)
    ?.  (same-model u.profile profile.act)
      (fail-action %conflict %model-changed)
    =/  req=packet-request
      %*  .  *packet-request
        work           [%capture our.bol %root id.act]
        attempt        1
        scope          [%capture id.act]
        profile        u.profile
        mode           %capture
        objective      goal.u.session
        title          title.u.session
        front          source.u.session
        selections     (complete-selections [%capture id.act] selections.act)
        max-bytes      max-bytes.act
        excerpt-bytes  excerpt-bytes.act
      ==
    =/  built  (build-packet:ev our.bol now.bol req contexts.state evidence.state)
    =.  evidence.state  store.built
    =/  retained=(unit @ux)
      ?:((~(has by packets.evidence.state) id.packet.built) `id.packet.built ~)
    =.  captures.state  (~(put by captures.state) id.act u.session(packet retained))
    ?^  blocked.packet.built  (fail-action %blocked u.blocked.packet.built)
    [~ state]
      %stage-card
    =/  maybe-session  (~(get by captures.state) capture.act)
    ?~  maybe-session  [~ state]
    =/  session  u.maybe-session
    ?.  =(%open status.session)  [~ state]
    =/  maybe-stack  (~(get by stacks.state) stack.act)
    ?~  maybe-stack  [~ state]
    ?:  (~(has by items.u.maybe-stack) card.act)  [~ state]
    ?:  (~(has by proposals.session) proposal.act)  [~ state]
    =/  draft=proposal
      :*  proposal.act
          stack.act
          card.act
          title.act
          front.act
          back.act
          rationale.act
          source.act
          created-by.act
          now.bol
          objective.act
          claim.act
          why-new.act
          caveat.act
          packet.act
          citations.act
          ~
          preconditions.act
      ==
    =/  preview  (proposal-preview:effects our.bol now.bol stacks.state versions.operating.state draft evidence.state learning.state)
    ?.  =(%ok status.preview)  (fail-action status.preview reason.preview)
    =/  staged
      (stage-artifact:memory our.bol now.bol capture.act session draft learning.state evidence.state contexts.state)
    =.  learning.state  store.staged
    ?^  error.staged  (fail-action %blocked u.error.staged)
    =.  draft  draft.staged
    =.  proposals.session
      (~(put by proposals.session) proposal.act draft)
    =.  captures.state
      (~(put by captures.state) capture.act session)
    [~ state]
      %approve-proposal
    =/  maybe-session  (~(get by captures.state) capture.act)
    ?~  maybe-session  [~ state]
    =/  session  u.maybe-session
    =/  maybe-draft  (~(get by proposals.session) proposal.act)
    ?~  maybe-draft  [~ state]
    =/  draft  u.maybe-draft
    =/  preview  (proposal-preview:effects our.bol now.bol stacks.state versions.operating.state draft evidence.state learning.state)
    ?.  =(digest.act digest.preview)  (fail-action %conflict %plan-digest-mismatch)
    ?.  =(%ok status.preview)  (fail-action status.preview reason.preview)
    ?~  artifact.draft  (fail-action %blocked %artifact-unavailable)
    =/  retained  (~(get by artifacts.learning.state) u.artifact.draft)
    ?~  retained  (fail-action %blocked %artifact-unavailable)
    ?~  packet.draft  (fail-action %blocked %packet-unavailable)
    =/  packet  (~(get by packets.evidence.state) u.packet.draft)
    ?~  packet  (fail-action %blocked %packet-unavailable)
    =/  error  (artifact-error:memory u.retained provider.profile.request.u.packet contexts.state evidence.state versions.operating.state)
    ?^  error  (fail-action %blocked u.error)
    =/  mark  (card-fingerprint:memory our.bol stack.draft title.draft front.draft back.draft)
    =/  live  (fall (~(get by library-index.learning.state) mark) *(set entity-key))
    ?^  live  (fail-action %blocked %duplicate-live-card)
    =/  decision  (decide-artifact:memory our.bol now.bol u.artifact.draft %approved ~ learning.state)
    ?^  error.decision  (fail-action %blocked u.error.decision)
    =^  add-cards  state  (commit-preview preview)
    =.  learning.state  store.decision
    =.  approved.session  +(approved.session)
    =.  state  (settle-proposal capture.act proposal.act session)
    =/  origin=provenance:seer-types
      :*  %capture
          capture.act
          source.draft
          rationale.draft
          created-by.draft
          created-at.draft
          now.bol
          packet.draft
          citations.draft
          artifact.draft
          ~
      ==
    =.  provenance.state
      (~(put by provenance.state) [stack.draft card.draft] origin)
    [add-cards state]
      %reject-proposal
    =/  maybe-session  (~(get by captures.state) capture.act)
    ?~  maybe-session  [~ state]
    =/  session  u.maybe-session
    ?:  !(~(has by proposals.session) proposal.act)  [~ state]
    =/  draft  (~(got by proposals.session) proposal.act)
    ?:  ?&  ?=(^ form-fence)
            !=(u.form-fence ?~(artifact.draft '' (scot %ux u.artifact.draft)))
        ==
      (fail-action %conflict %stale-form)
    ?~  artifact.draft  (fail-action %blocked %artifact-unavailable)
    =/  decision  (decide-artifact:memory our.bol now.bol u.artifact.draft %rejected reason.act learning.state)
    ?^  error.decision  (fail-action %blocked u.error.decision)
    =.  learning.state  store.decision
    =.  rejected.session  +(rejected.session)
    [~ (settle-proposal capture.act proposal.act session)]
      %discard-capture
    =/  maybe-session  (~(get by captures.state) capture.act)
    ?~  maybe-session  [~ state]
    =/  session  u.maybe-session
    ?:  ?&(?=(^ form-fence) !=(u.form-fence (scot %ux (shax (jam proposals.session)))))
      (fail-action %conflict %stale-form)
    =/  drafts  ~(val by proposals.session)
    =.  learning.state
      =/  store  learning.state
      |-
      ?~  drafts  store
      ?~  artifact.i.drafts  $(drafts t.drafts)
      =/  decision  (decide-artifact:memory our.bol now.bol u.artifact.i.drafts %rejected ~ store)
      $(drafts t.drafts, store store.decision)
    =.  rejected.session
      (add rejected.session (lent ~(tap by proposals.session)))
    =.  proposals.session  ~
    =.  status.session  %complete
    =.  captures.state
      (~(put by captures.state) capture.act session)
    [~ state]
      %delete-capture
    =/  maybe-session  (~(get by captures.state) capture.act)
    ?~  maybe-session  [~ state]
    ?.  =(%complete status.u.maybe-session)  [~ state]
    =.  captures.state  (~(del by captures.state) capture.act)
    =.  state  (archive-context-scope [%capture capture.act])
    [~ state]
      %add-context-source
    ?:  ?|  (~(has by contexts.state) id.act)
            (gte (lent (skim ~(val by contexts.state) |=(source=context-source active.source))) 512)
            (gte (scope-source-count scope.act) 64)
            =(0 (met 3 label.act))
            (gth (met 3 label.act) 240)
            (gth (met 3 locator.act) 2.048)
            (gth (met 3 content.act) 131.072)
            !(context-scope-exists scope.act)
            ?&  ?=(?(%note %file) kind.act)
                =(0 (met 3 content.act))
            ==
            ?&  =(%web kind.act)
                =(0 (met 3 locator.act))
            ==
        ==
      [~ state]
    =/  source=context-source
      %*  .  *context-source
        id               id.act
        scope            scope.act
        kind             kind.act
        label            label.act
        locator          locator.act
        status           %pending
        active           %.y
        egress           ~
        policy-revision  1
        created-at       now.bol
        updated-at       now.bol
      ==
    =.  contexts.state  (~(put by contexts.state) id.act source)
    =.  context-count.state  +(context-count.state)
    =?  recent-clay.state  =(%clay kind.act)
      %+  scag  8
      ^-  (list @t)
      :-  locator.act
      (skip recent-clay.state |=(l=@t =(l locator.act)))
    ?:  =(%web kind.act)  [~ state]
    ?.  =(%clay kind.act)
      (accept-context source content.act %full locator.act ~ %owner-text)
    =/  foreign  (foreign-clay-locator kind.act locator.act)
    ?~  foreign  (attach-clay-context id.act source %add)
    (fetch-shared id.act generation.source u.foreign)
      %set-context-egress
    =/  found  (~(get by contexts.state) id.act)
    ?~  found  [~ state]
    =/  source  u.found
    ?:  ?&(?=(^ form-fence) !=(u.form-fence (scot %ud policy-revision.source)))
      (fail-action %conflict %stale-form)
    ?:  =(providers.act egress.source)  [~ state]
    =.  source
      source(egress providers.act, policy-revision +(policy-revision.source), updated-at now.bol)
    [~ state(contexts (~(put by contexts.state) id.act source))]
      %rename-context-source
    =/  found  (~(get by contexts.state) id.act)
    ?~  found  [~ state]
    ?.  ?&(=(our.bol src.bol) (lte (met 3 label.act) 240) !=('' label.act))
      [~ state]
    =/  source  u.found(label label.act, updated-at now.bol)
    [~ state(contexts (~(put by contexts.state) id.act source))]
      %archive-orphan-contexts
    =/  rows  ~(tap by contexts.state)
    |-
    ?~  rows  [~ state]
    =/  [id=@tas source=context-source]  i.rows
    ?:  ?|(!active.source (context-scope-exists scope.source))
      $(rows t.rows)
    $(rows t.rows, state (deactivate-source id source))
      %remove-context-source
    =/  maybe-source  (~(get by contexts.state) id.act)
    ?~  maybe-source  [~ state]
    [~ (deactivate-source id.act u.maybe-source)]
      %finish-context-source
    =/  maybe-source  (~(get by contexts.state) id.act)
    ?~  maybe-source  [~ state]
    =/  source  u.maybe-source
    ?.  ?&(active.source =(%working status.source) =(attempt.act attempt.source))
      (fail-action %blocked %attempt-fenced)
    (accept-context source content.act %full final-locator.act ~ %web-text)
      %fail-context-source
    =/  maybe-source  (~(get by contexts.state) id.act)
    ?~  maybe-source  [~ state]
    =/  source  u.maybe-source
    ?.  ?&(active.source =(%working status.source) =(attempt.act attempt.source))
      (fail-action %blocked %attempt-fenced)
    =.  status.source  %failed
    =.  error.source  error.act
    =.  updated-at.source  now.bol
    =.  contexts.state  (~(put by contexts.state) id.act source)
    (fail-action %blocked error.act)
      ?(%refresh-context-source %retry-context-source)
    =/  maybe-source  (~(get by contexts.state) id.act)
    ?~  maybe-source  [~ state]
    =/  source  u.maybe-source
    ?.  ?&  active.source
            !=(%pending status.source)
            !=(%working status.source)
        ==
      [~ state]
    =/  foreign  (foreign-clay-locator kind.source locator.source)
    =/  remote  ?|(=(%web kind.source) ?=(^ foreign))
    ?:  ?&(=(%retry-context-source -.act) !?&(=(%failed status.source) remote))
      [~ state]
    =.  generation.source  +(generation.source)
    ?:  remote
      =.  contexts.state
        (~(put by contexts.state) id.act source(status %pending, error '', updated-at now.bol))
      ?~  foreign  [~ state]
      (fetch-shared id.act generation.source u.foreign)
    ?:  =(%clay kind.source)  (attach-clay-context id.act source %refresh)
    =/  body  (context-body source evidence.state)
    ?~  body  [~ state]
    (accept-context source u.body %full locator.source ~ %owner-text)
      %fetch-remote-manifest
    ?.  =(our.bol src.bol)  [~ state]
    (fetch-remote-manifest who.act)
      %share-clay-context
    ?.  =(our.bol src.bol)  [~ state]
    ?.  ?=([@ @ @ *] pax.act)  [~ state]
    =/  file-mark=@ta  (rear `path`t.pax.act)
    ?.  (~(has in clay-text-marks) file-mark)  [~ state]
    =/  label  (spat [(scot %p our.bol) pax.act])
    =/  file  (read-shared-file pax.act)
    ?~  file  [~ state]
    =/  old  (~(get by shared-context.state) pax.act)
    =/  file-rev=@ud  ?~(old 1 +(rev.u.old))
    =.  shared-context.state
      %+  ~(put by shared-context.state)  pax.act
      [file-rev label file-mark (met 3 content.u.file)]
    [~ state(shared-manifest-rev +(shared-manifest-rev.state))]
      %unshare-clay-context
    ?.  =(our.bol src.bol)  [~ state]
    =/  old  (~(get by shared-context.state) pax.act)
    ?~  old  [~ state]
    =.  shared-context.state
      (~(del by shared-context.state) pax.act)
    [~ state(shared-manifest-rev +(shared-manifest-rev.state))]
      %ask-card
    ?.  (form-version-current [%card owner.act stak.act item.act])  (fail-action %conflict %stale-form)
    ?:  ?|  =(0 (met 3 prompt.act))
            (~(has by questions.state) id.act)
            ?&  =(%edit mode.act)
                !=(our.bol owner.act)
            ==
        ==
      [~ state]
    =/  question=card-question
      %*  .  *card-question
        id          id.act
        owner       owner.act
        stack       stak.act
        card        item.act
        mode        mode.act
        prompt      prompt.act
        profile     profile.act
        created-at  now.bol
        updated-at  now.bol
      ==
    (prepare-question question selections.act max-bytes.act excerpt-bytes.act 1)
      %replace-assistant-models
    ::  Only the named provider's profiles are replaced; the other
    ::  provider's catalog keeps its own observation.
    =/  kept=(map @tas assistant-model)
      %-  malt
      %+  skip  ~(tap by models.state)
      |=([id=@tas profile=assistant-model] =(provider.act provider.profile))
    =/  rows  profiles.act
    =/  catalog=(map @tas assistant-model)  kept
    |-
    ?~  rows
      =.  catalog-revision.operating.state  +(catalog-revision.operating.state)
      [~ state(models catalog)]
    =/  profile  i.rows
    ?.  ?&  (bounded-text:ev id.profile 128)
            (bounded-text:ev selector.profile 512)
            (bounded-text:ev model.profile 512)
            !=('' label.profile)
            (bounded-text:ev label.profile 240)
            !(~(has by catalog) id.profile)
        ==
      (fail-action %invalid %invalid-model-catalog)
    =.  catalog  (~(put by catalog) id.profile profile(origin origin.act, registered-at now.bol))
    $(rows t.rows)
      %answer-card-question
    =/  maybe-question  (~(get by questions.state) id.act)
    ?~  maybe-question  [~ state]
    =/  question  u.maybe-question
    ?.  ?&  =(%working status.question)
            =(%ask mode.question)
            =(attempt.act attempt.question)
        ==
      (fail-action %blocked %attempt-fenced)
    =/  error  (question-result-error question citations.act)
    ?^  error  (block-question question u.error)
    =/  retained
      (record-explanation:memory our.bol now.bol (need (question-packet question)) response.act citations.act %explanation learning.state evidence.state contexts.state)
    ?^  error.retained  (block-question question u.error.retained)
    =.  learning.state  store.retained
    =.  citations.question  citations.act
    [~ (store-answer question response.act usage.act (met 3 response.act))]
      %apply-card-edit
    =/  maybe-question  (~(get by questions.state) id.act)
    ?~  maybe-question  [~ state]
    =/  question  u.maybe-question
    ?.  ?&  =(%working status.question)
            =(%edit mode.question)
            =(attempt.act attempt.question)
            =(our.bol owner.question)
        ==
      (fail-action %blocked %attempt-fenced)
    =/  error  (question-result-error question citations.act)
    ?^  error  (block-question question u.error)
    =.  citations.question  citations.act
    =/  retained
      (record-explanation:memory our.bol now.bol (need (question-packet question)) response.act citations.act %correction learning.state evidence.state contexts.state)
    ?^  error.retained  (block-question question u.error.retained)
    =.  learning.state  store.retained
    =/  edit-act=action
      :*  %edit-item
          our.bol
          stack.question
          card.question
          title.act
          [read=*rule:clay write=*rule:clay]
          front.act
          back.act
      ==
    =^  edit-cards  state  (poke-seer-action edit-act)
    =.  result-title.question  title.act
    =.  result-front.question  front.act
    =.  result-back.question   back.act
    =/  bytes  :(add (met 3 title.act) (met 3 front.act) (met 3 back.act) (met 3 response.act))
    [edit-cards (store-answer question response.act usage.act bytes)]
      %fail-card-question
    =/  maybe-question  (~(get by questions.state) id.act)
    ?~  maybe-question  [~ state]
    =/  question  u.maybe-question
    ?.  ?&(=(%working status.question) =(attempt.act attempt.question))
      (fail-action %blocked %attempt-fenced)
    (block-question question response.act)
      %retry-card-question
    ?.  (work-form-current [%question our.bol %root id.act])  (fail-action %conflict %stale-form)
    =/  maybe-question  (~(get by questions.state) id.act)
    ?~  maybe-question  [~ state]
    =/  question  u.maybe-question
    ?:  =('evidence-purged' response.question)  (fail-action %blocked %evidence-purged)
    ?.  =(%failed status.question)  [~ state]
    =/  packet  (question-packet question)
    ?~  packet  (block-question question %packet-unavailable)
    =/  error  (question-subject-error question u.packet versions.operating.state)
    ?^  error  (block-question question u.error)
    =/  edit-error  ?:(=(%edit mode.question) (edit-subject-error u.packet) ~)
    ?^  edit-error  (fail-action %conflict u.edit-error)
    %:  prepare-question
      question
      selections.request.u.packet
      max-bytes.request.u.packet
      excerpt-bytes.request.u.packet
      +(attempt.question)
    ==
      %delete-card-question
    ?.  (work-form-current [%question our.bol %root id.act])  (fail-action %conflict %stale-form)
    =/  question  (~(get by questions.state) id.act)
    ?~  question  [~ state]
    =.  questions.state  (~(del by questions.state) id.act)
    ?.  =(%working status.u.question)  [~ state]
    =/  key=entity-key  [%question our.bol %root id.act]
    [(cancel-cards key attempt.u.question) (mark-unknown key %cancelled)]
      %request-change
    ?:  (~(has by changes.state) id.act)  (fail-action %conflict %change-id-in-use)
    ?.  ?&(!=('' prompt.act) (bounded-text:ev prompt.act 131.072))
      (fail-action %invalid %invalid-change-prompt)
    =/  profile  (generation-model id.profile.act)
    ?~  profile  (fail-action %blocked %model-unavailable)
    ?.  (same-model u.profile profile.act)
      (fail-action %conflict %model-changed)
    =/  request=change-request
      %*  .  *change-request
        id          id.act
        target      target.act
        prompt      prompt.act
        profile     u.profile
        created-at  now.bol
        updated-at  now.bol
        status      ?:(start.act %pending %draft)
      ==
    =.  changes.state  (~(put by changes.state) id.act request)
    [~ state]
      %start-change
    =/  request  (~(get by changes.state) id.act)
    ?~  request  (fail-action %blocked %change-not-found)
    ?.  =(%draft status.u.request)  (fail-action %blocked %change-not-draft)
    [~ state(changes (~(put by changes.state) id.act u.request(status %pending, updated-at now.bol)))]
      %propose-change
    ?:  (~(has by changes.state) id.act)  (fail-action %conflict %change-id-in-use)
    ?.  ?&  !=('' prompt.act)
            (bounded-text:ev prompt.act 131.072)
            !=('' summary.act)
            (bounded-text:ev summary.act 32.768)
        ==
      (fail-action %invalid %invalid-change-summary)
    =/  preview
      (validate-change:effects our.bol now.bol stacks.state versions.operating.state operations.act preconditions.act id.act contexts.state)
    ?.  =(%ok status.preview)  (fail-action status.preview reason.preview)
    =/  request=change-request
      %*  .  *change-request
        id             id.act
        target         %library
        prompt         prompt.act
        summary        summary.act
        operations     operations.act
        preconditions  preconditions.act
        plan           `digest.preview
        created-at     now.bol
        updated-at     now.bol
        status         %ready
      ==
    [~ state(changes (~(put by changes.state) id.act request))]
      %finish-change
    =/  maybe-request  (~(get by changes.state) id.act)
    ?~  maybe-request  [~ state]
    =/  request  u.maybe-request
    ?.  ?&(=(%working status.request) =(attempt.act attempt.request))
      (fail-action %blocked %attempt-fenced)
    ?.  ?&((utf8-valid:ev summary.act) (utf8-valid:ev artifact.act))
      (fail-action %invalid %invalid-change-output)
    ?~  packet.request  (fail-action %blocked %packet-unavailable)
    =/  packet  (~(get by packets.evidence.state) u.packet.request)
    ?~  packet  (fail-action %blocked %packet-unavailable)
    =/  error  (validate-citations:ev u.packet citations.act evidence.state)
    ?^  error  (fail-action %blocked u.error)
    =/  observed=(unit (list entity-precondition))
      ?:  =(%desk target.request)  `~
      (observed-plan-fences operations.act scope-preconditions.request)
    ?~  observed  (fail-action %conflict %unobserved-plan-target)
    =/  preview=(unit plan-preview)
      ?:  =(%desk target.request)  ~
      `(validate-change:effects our.bol now.bol stacks.state versions.operating.state operations.act u.observed id.act contexts.state)
    ?:  ?&(?=(^ preview) !=(%ok status.u.preview))
      (fail-action status.u.preview reason.u.preview)
    =.  preconditions.request  u.observed
    =.  plan.request  ?~(preview ~ `digest.u.preview)
    =.  citations.request   citations.act
    =.  status.request      %ready
    =.  summary.request     summary.act
    =.  operations.request  operations.act
    =.  artifact.request    artifact.act
    =.  updated-at.request  now.bol
    =.  changes.state  (~(put by changes.state) id.act request)
    =/  bytes
      ;:  add
        (met 3 summary.act)
        (met 3 artifact.act)
        (roll operations.act |=([op=state-operation n=@ud] (add n (operation-bytes:effects op))))
      ==
    =.  state  (record-usage [%change our.bol %root id.act] usage.act citations.act bytes)
    [~ state]
      %fail-change
    =/  maybe-request  (~(get by changes.state) id.act)
    ?~  maybe-request  [~ state]
    =/  request  u.maybe-request
    ?.  ?&(=(%working status.request) =(attempt.act attempt.request))
      (fail-action %blocked %attempt-fenced)
    =/  failure  (provider-failure response.act)
    =.  status.request      %failed
    =.  response.request    reason.failure
    =.  updated-at.request  now.bol
    =.  changes.state  (~(put by changes.state) id.act request)
    (fail-action failure)
      %apply-change
    =/  maybe-request  (~(get by changes.state) id.act)
    ?~  maybe-request  [~ state]
    =/  request  u.maybe-request
    ?.  ?&  =(%ready status.request)
            =(%library target.request)
        ==
      [~ state]
    =/  preview  (change-preview id.act)
    ?.  ?&(=(plan.request `digest.act) =(digest.act digest.preview))
      (fail-action %conflict %plan-digest-mismatch)
    ?.  =(%ok status.preview)  (fail-action status.preview reason.preview)
    =/  evidence-error=(unit @tas)
      ?~  packet.request  ~
      =/  packet  (~(get by packets.evidence.state) u.packet.request)
      ?~  packet  `%packet-unavailable
      (packet-egress-error:ev u.packet contexts.state evidence.state)
    ?^  evidence-error  (fail-action %blocked u.evidence-error)
    =^  operation-cards  state  (commit-preview preview)
    ::  Cards created by an approved plan carry the plan as their
    ::  provenance, exactly as capture-approved cards carry the capture.
    =/  created  operations.request
    |-
    ?^  created
      =/  op  i.created
      ?.  =(%create-card kind.op)  $(created t.created)
      =/  origin=provenance:seer-types
        :*  %plan
            id.act
            'change-plan'
            summary.request
            (rap 3 (scot %tas provider.profile.request) '/' model.profile.request ~)
            created-at.request
            now.bol
            packet.request
            citations.request
            ~
            ~
        ==
      =.  provenance.state  (~(put by provenance.state) [stack.op card.op] origin)
      $(created t.created)
    =.  status.request      %applied
    =.  response.request    'Plan applied after approval.'
    =.  updated-at.request  now.bol
    =.  changes.state  (~(put by changes.state) id.act request)
    [operation-cards state]
      %reject-change
    =/  maybe-request  (~(get by changes.state) id.act)
    ?~  maybe-request  [~ state]
    =/  request  u.maybe-request
    ?.  ?|  =(%ready status.request)
            =(%draft status.request)
            =(%failed status.request)
        ==
      [~ state]
    =.  status.request      %rejected
    =.  response.request    'Request rejected.'
    =.  updated-at.request  now.bol
    =.  changes.state  (~(put by changes.state) id.act request)
    [~ state]
      %retry-change
    ?.  (work-form-current [%change our.bol %root id.act])  (fail-action %conflict %stale-form)
    =/  maybe-request  (~(get by changes.state) id.act)
    ?~  maybe-request  [~ state]
    =/  request  u.maybe-request
    ?:  =('evidence-purged' response.request)  (fail-action %blocked %evidence-purged)
    ?.  =(%failed status.request)  [~ state]
    =.  status.request      %pending
    =.  summary.request     ''
    =.  operations.request  ~
    =.  artifact.request    ''
    =.  response.request    ''
    =.  packet.request  ~
    =.  plan.request  ~
    =.  preconditions.request  ~
    =.  scope-preconditions.request  ~
    =.  citations.request  ~
    =.  updated-at.request  now.bol
    =.  changes.state  (~(put by changes.state) id.act request)
    [~ state]
      %delete-change
    =/  maybe-request  (~(get by changes.state) id.act)
    ?~  maybe-request  [~ state]
    ?.  ?|  =(%applied status.u.maybe-request)
            =(%rejected status.u.maybe-request)
            =(%failed status.u.maybe-request)
        ==
      [~ state]
    =.  changes.state  (~(del by changes.state) id.act)
    =.  state  (archive-context-scope [%change id.act])
    [~ state]
      %request-login
    ::  Both the provider and the login ID must be free. The request
    ::  map and response wires identify a login by ID, not provider.
    =/  active=?
      %+  lien  ~(tap by logins.state)
      |=  [id=@tas req=login-request]
      ?&  ?|(=(id.act id) =(provider.act provider.req))
          ?=(?(%pending %working %challenge) status.req)
      ==
    ?:  active  [~ state]
    ::  settings reuses the login id. keep a cancelled exchange's wire
    ::  distinct if the next sign-in starts before its reply arrives.
    =/  old  (~(get by logins.state) id.act)
    =.  logins.state
      %-  malt
      %+  skip  ~(tap by logins.state)
      |=  [id=@tas req=login-request]
      =(provider.act provider.req)
    =/  req=login-request
      %*  .  *login-request
        id          id.act
        provider    provider.act
        status      %pending
        attempt     ?~(old 0 ?:(=('account-changed' message.u.old) attempt.u.old 0))
        created-at  now.bol
        updated-at  now.bol
      ==
    =.  logins.state  (~(put by logins.state) id.act req)
    [~ state]
      %post-login-challenge
    =/  maybe-login  (~(get by logins.state) id.act)
    ?~  maybe-login  [~ state]
    =/  req  u.maybe-login
    ?.  ?&(=(%working status.req) =(attempt.act attempt.req))
      (fail-action %blocked %attempt-fenced)
    ?.  ?&  !=('' auth-url.act)
            (valid-auth-url provider.req auth-url.act)
            (bounded-text:ev auth-url.act 2.048)
            (bounded-text:ev user-code.act 1.024)
            (bounded-text:ev device-id.act 1.024)
        ==
      (fail-action %invalid %invalid-login-challenge)
    =/  next=login-request
      %=  req
        status      %challenge
        auth-url    auth-url.act
        user-code   user-code.act
        device-id   device-id.act
        interval    interval.act
        updated-at  now.bol
      ==
    =.  logins.state  (~(put by logins.state) id.act next)
    :_  state
    ~[(login-poll-wait next)]
      %submit-login-code
    =/  maybe-login  (~(get by logins.state) id.act)
    ?~  maybe-login  [~ state]
    =/  req  u.maybe-login
    ?.  =(%challenge status.req)  [~ state]
    ?.  ?&  !=('' code.act)
            (bounded-text:ev code.act 8.192)
            !(lien (trip code.act) |=(ch=@ ?|(=(0 ch) =(10 ch) =(13 ch))))
        ==
      (fail-action %invalid %invalid-login-code)
    ?.  =(%claude provider.req)  (fail-action %blocked %action-not-applicable)
    ?:  ?&(?=(^ deadline.req) (gte now.bol u.deadline.req))
      $(act [%fail-login id.act attempt.req %expired])
    =/  parts  (split-pasted-code:oa (crip (trim-tape:oa (trip code.act))))
    ?:  =('' code.parts)  (fail-action %invalid %invalid-login-code)
    ?.  ?&(!=('' state.parts) =(nonce.req state.parts))
      (fail-action %invalid %invalid-login-state)
    =.  logins.state  (~(put by logins.state) id.act (exchange-login req))
    :_  state
    :~  %+  iris-card:net  (login-wire id.act %exchange attempt.req)
        (claude-exchange-request:oa code.parts nonce.req verifier.req)
    ==
      %finish-login
    =/  maybe-login  (~(get by logins.state) id.act)
    ?~  maybe-login  [~ state]
    =/  req  u.maybe-login
    ?:  =(%done status.req)  [~ state]
    ?.  ?&(?=(?(%working %challenge) status.req) =(attempt.act attempt.req))
      (fail-action %blocked %attempt-fenced)
    =/  next  (reset-login req %done '')
    =.  logins.state  (~(put by logins.state) id.act next)
    [~ state]
      %fail-login
    =/  maybe-login  (~(get by logins.state) id.act)
    ?~  maybe-login  [~ state]
    =/  req  u.maybe-login
    ?:  ?|(=(%done status.req) =(%failed status.req))  [~ state]
    ?.  =(attempt.act attempt.req)  (fail-action %blocked %attempt-fenced)
    =/  next  (reset-login req %failed (scot %tas message.act))
    =.  logins.state  (~(put by logins.state) id.act next)
    :_  state(operating operating.state(failure `[%blocked message.act]))
    (login-cancel-cards req)
      %retry-login
    =/  maybe-login  (~(get by logins.state) id.act)
    ?~  maybe-login  [~ state]
    =/  req  u.maybe-login
    ?.  =(%failed status.req)  [~ state]
    =/  next  (reset-login req %pending '')
    =.  logins.state  (~(put by logins.state) id.act next)
    [~ state]
      %cancel-login
    =/  maybe-login  (~(get by logins.state) id.act)
    ?~  maybe-login  [~ state]
    =/  req  u.maybe-login
    ?:  ?|(=(%done status.req) =(%failed status.req))
      =.  logins.state  (~(del by logins.state) id.act)
      [~ state]
    =/  next  (reset-login req %failed 'cancelled')
    =.  logins.state  (~(put by logins.state) id.act next)
    [(login-cancel-cards req) state]
  ==
::
++  packet-depends
  |=  [ref=(unit @ux) citations=(list evidence-citation) ids=(set @ux)]
  ^-  ?
  ?:  (lien citations |=(cite=evidence-citation (~(has in ids) snapshot.cite)))  %.y
  ?~  ref  %.n
  =/  packet  (~(get by packets.evidence.state) u.ref)
  ?~  packet  %.n
  !=(~ (~(int in (packet-snapshots:memory u.packet)) ids))
::
++  purge-retained
  |=  ids=(set @ux)
  ^-  (quip card _state)
  ?:  (gth (lent ~(tap in ids)) 128)  (fail-action %budget-exhausted %purge-limit)
  =/  protected
    %+  lien  ~(tap by provenance.state)
    |=  [key=[stack=@tas card=@tas] origin=provenance:seer-types]
    =/  parent  (~(get by stacks.state) stack.key)
    ?~  parent  %.n
    ?&  (~(has by items.u.parent) card.key)
        (packet-depends packet.origin citations.origin ids)
    ==
  ?:  protected  (fail-action %blocked %approved-card-dependency)
  =/  purged  (purge-snapshots:memory ids evidence.state learning.state)
  =.  evidence.state  evidence.purged
  =.  learning.state  store.purged
  =.  questions.state
    %-  ~(run by questions.state)
    |=  question=card-question
    ?.  (packet-depends packet.question citations.question ids)  question
    %=  question
      title         ''
      front         ''
      back          ''
      prompt        ''
      response      'evidence-purged'
      result-title  ''
      result-front  ''
      result-back   ''
      citations     (turn citations.question |=(cite=evidence-citation cite(quote '')))
      status        ?:(=(%answered status.question) %answered %failed)
      updated-at    now.bol
    ==
  =.  changes.state
    %-  ~(run by changes.state)
    |=  request=change-request
    ?.  (packet-depends packet.request citations.request ids)  request
    %=  request
      prompt      ''
      summary     ''
      operations  ~
      artifact    ''
      response    'evidence-purged'
      citations   (turn citations.request |=(cite=evidence-citation cite(quote '')))
      status      ?:(?=(?(%applied %ready %rejected) status.request) status.request %failed)
      updated-at  now.bol
    ==
  =.  captures.state
    %-  ~(run by captures.state)
    |=  session=capture
    =/  dependent  (packet-depends packet.session ~ ids)
    =/  proposals
      %-  ~(run by proposals.session)
      |=  draft=proposal
      ?.  (packet-depends packet.draft citations.draft ids)  draft
      %=  draft
        title      ''
        front      ''
        back       ''
        rationale  ''
        source     ''
        objective  ''
        claim      ''
        why-new    ''
        caveat     ''
        citations  (turn citations.draft |=(cite=evidence-citation cite(quote '')))
      ==
    session(proposals proposals, title ?:(dependent '' title.session), goal ?:(dependent '' goal.session), source ?:(dependent '' source.session))
  =.  contexts.state
    %-  ~(run by contexts.state)
    |=  source=context-source
    ?~  snapshot.source  source
    ?.  (~(has in ids) u.snapshot.source)  source
    source(status %failed, error 'evidence-purged', generation +(generation.source), updated-at now.bol)
  [~ state]
::
::  Purge has already redacted the rows and reindexed the failed jobs.
::  Cancel only transports that were active before that transition.
::
++  cancel-purged
  |=  [before=seer-state keys=(list entity-key) moves=(list card)]
  ^-  (quip card _state)
  |-
  ?~  keys  [moves state]
  =/  key  i.keys
  ?.  ?=(?(%question %change %context) kind.key)  $(keys t.keys)
  =/  keen  ?:(=(%context kind.key) (~(get by outstanding-keens.before) id.key) ~)
  ?^  keen
    =/  source  (~(got by contexts.before) id.key)
    =.  outstanding-keens.state  (~(del by outstanding-keens.state) id.key)
    ?.  ?&(active.source =(%pending status.source))  $(keys t.keys)
    =/  leave  (leave-shared-fetch id.key generation.source who.u.keen)
    $(keys t.keys, moves [leave moves])
  =/  job  (~(get by jobs.operating.before) key)
  ?~  job  $(keys t.keys)
  =/  running  =(%running execution.u.job)
  =/  current  (~(get by jobs.operating.state) key)
  =?  state  ?&(!=(%context kind.key) ?=(^ current) =(%failed execution.u.current))
    =/  effect  ?:(?|(running =(%unknown effect.u.job)) %unknown effect.u.current)
    (put-work key u.current(effect effect, retryable %.n, stop-reason `%evidence-purged))
  ?.  running  $(keys t.keys)
  $(keys t.keys, moves (weld (cancel-cards(state before) key attempt.u.job) moves))
::
++  collect-retained
  ^-  (quip card _state)
  =/  keep-packets=(set @ux)  ~
  =/  keep-snapshots=(set @ux)
    =/  rows  contexts.state
    =/  kept=(set @ux)  ~
    |-  ^-  (set @ux)
    ?~  rows  kept
    =?  kept  ?&(active.q.n.rows ?=(^ snapshot.q.n.rows))
      (~(put in kept) u.snapshot.q.n.rows)
    =.  kept  $(rows l.rows)
    $(rows r.rows)
  ::  Existing live records are explicit dependencies, including answered
  ::  explanations. Deleting a record releases it; unlink does not purge it.
  =/  retain-packets
    |*  [rows=(tree (pair)) kept=(set @ux) packet-of=$-(* (unit @ux))]
    |-  ^-  (set @ux)
    ?~  rows  kept
    =/  packet  (packet-of q.n.rows)
    =?  kept  ?=(^ packet)  (~(put in kept) u.packet)
    =.  kept  $(rows l.rows)
    $(rows r.rows)
  =.  keep-packets  (retain-packets questions.state keep-packets |=(row=card-question packet.row))
  =.  keep-packets  (retain-packets changes.state keep-packets |=(row=change-request packet.row))
  =.  keep-packets  (retain-packets provenance.state keep-packets |=(row=provenance:seer-types packet.row))
  =.  keep-packets
    =/  rows  captures.state
    |-  ^-  (set @ux)
    ?~  rows  keep-packets
    =.  keep-packets
      ?~  packet.q.n.rows  keep-packets
      (~(put in keep-packets) u.packet.q.n.rows)
    =.  keep-packets  (retain-packets proposals.q.n.rows keep-packets |=(row=proposal packet.row))
    =.  keep-packets  $(rows l.rows)
    $(rows r.rows)
  =/  keep-artifacts=(set @ux)
    =/  from-provenance=(list @ux)
      (murn ~(val by provenance.state) |=(origin=provenance:seer-types artifact.origin))
    =/  from-captures=(list @ux)
      %-  zing
      %+  turn  ~(val by captures.state)
      |=  session=capture
      (murn ~(val by proposals.session) |=(draft=proposal artifact.draft))
    (silt (weld from-provenance from-captures))
  =/  kept
    (collect-unused:memory now.bol (sub now.bol ~d30) keep-packets keep-snapshots keep-artifacts evidence.state learning.state)
  [~ state(evidence evidence.kept, learning store.kept)]
::
++  operation-result
  |=  raw=@t
  ^-  json
  ?:  (gth (met 3 raw) 4.096)  (error-json 'invalid-query' 'operation receipt')
  =/  query
    %-  mole
    |.  (need ((soft ,[epoch=@da operation=@t expected=(unit @ux)]) (cue (slav %uv raw))))
  ?~  query  (error-json 'invalid-query' 'operation receipt')
  (receipt-json:effects (operation-receipt-at:effects operating.state epoch.u.query operation.u.query expected.u.query) 32.768)
::
::  ship-native execution. every outbound request is a card whose wire
::  names the work and its attempt; only a response for the current
::  attempt of a running record has any effect.
::
::  Count published text and quotes, not provider framing or JSON escapes.
::
++  record-usage
  |=  [key=entity-key usage=(unit @ud) citations=(list evidence-citation) bytes=@ud]
  ^-  _state
  =/  job  (~(get by jobs.operating.state) key)
  ?~  job  state
  %+  put-work  key
  %=  u.job
    usage                  usage
    consumed-output-bytes  (add bytes (citation-bytes:memory citations))
  ==
::
++  response-cap
  |=  kind=entity-kind
  ^-  @ud
  ?:  =(%context kind)  131.072
  ?:  =(%login kind)  65.536
  262.144
::
::  +whole-body: a finished response's body, ~ when it passes .cap. the
::  %progress signs cut off a body that streams in past its cap, but a
::  body that arrives whole never makes one, so each %finished branch
::  reads its body here
::
++  whole-body
  |=  [cap=@ud file=(unit mime-data:iris)]
  ^-  (unit @t)
  ::  The octet count includes trailing zero bytes absent from the atom.
  ?:  ?&(?=(^ file) (gth p.data.u.file cap))  ~
  =/  body  (body-text:net file)
  ?:  (gth (met 3 body) cap)  ~
  `body
::
++  request-wire
  |=  [key=entity-key attempt=@ud]
  ^-  wire
  /seer-request/[kind.key]/[id.key]/(scot %ud attempt)/(scot %ux (dispatch-token operating.state key attempt))
::
++  deadline-wire
  |=  [key=entity-key attempt=@ud]
  ^-  wire
  ?:  =(%login kind.key)  /seer-deadline/login/[id.key]/(scot %ud attempt)
  [%seer-deadline (slag 1 (request-wire key attempt))]
::
++  login-wire
  |=  [id=@tas step=@tas attempt=@ud]
  ^-  wire
  /seer-login/[id]/[step]/(scot %ud attempt)
::
::  The challenge and each pending reply start a new poll interval.
::  Its start identifies the request on both the Iris wire and cancel.
++  login-poll-step
  |=  req=login-request
  ^-  @tas
  (cat 3 'poll-' (decimal-text (@ud updated-at.req)))
::
++  login-poll-due
  |=  req=login-request
  ^-  @da
  (add updated-at.req (mul (max 2 interval.req) ~s1))
::
++  login-poll-wait
  |=  req=login-request
  ^-  card
  (wait-card:net /seer-poll/[id.req]/(scot %ud attempt.req) (login-poll-due req))
::
++  cancel-cards
  |=  [key=entity-key attempt=@ud]
  ^-  (list card)
  =/  job  (~(get by jobs.operating.state) key)
  ?:  ?&(?=(^ job) =(`%toil provider.u.job) =(attempt attempt.u.job))
    =/  cid  (toil-id key attempt packet.u.job (need deadline.u.job))
    =/  route  (toil-wire key cid)
    :~  [%pass route %agent [our.bol %toil] %leave ~]
        [%pass route %agent [our.bol %toil] %poke %toil-cancel !>(cid)]
    ==
  ?.  =(%login kind.key)  ~[(cancel-card:net (request-wire key attempt))]
  =/  req  (~(get by logins.state) id.key)
  ?~  req  ~
  ?.  =(attempt attempt.u.req)  ~
  (login-cancel-cards u.req)
::
::  The exchange request carries the verifier. Only the public challenge
::  and the existing deadline are still needed while waiting for Iris.
::
++  exchange-login
  |=  req=login-request
  ^-  login-request
  (public-login req(status %working, inflight `%exchange, updated-at now.bol))
::
++  reset-login
  |=  [req=login-request status=?(%pending %done %failed) message=@t]
  ^-  login-request
  %-  public-login
  req(status status, auth-url '', user-code '', message message, deadline ~, inflight ~, updated-at now.bol)
::
::  +login-cancel-cards: only the request this sign-in has in flight;
::  iris rejects a cancel for a wire with nothing outstanding.
::
++  login-cancel-cards
  |=  req=login-request
  ^-  (list card)
  ?~  inflight.req  ~
  ~[(cancel-card:net (login-wire id.req u.inflight.req attempt.req))]
::
++  http-failure
  |=  status=@ud
  ^-  @tas
  ?:  ?|(=(401 status) =(403 status))  %provider-unauthorized
  ?:  =(429 status)  %provider-rate-limited
  ?:  ?|(=(502 status) =(504 status))  %gateway-failure
  ?:  (gte status 500)  %provider-unavailable
  %provider-error
::
++  fence-running
  ^-  (quip card _state)
  =/  rows  ~(tap by jobs.operating.state)
  =|  moves=(list card)
  |-
  ?~  rows  [moves state]
  =/  [key=entity-key job=work-record]  i.rows
  ?.  ?=(?(%running %queued) execution.job)  $(rows t.rows)
  =/  running  =(%running execution.job)
  =/  stop  ?:(?&(running ?=(?(%question %change) kind.key)) %outcome-unknown %epoch-retired)
  =/  cancels  ?:(running (cancel-cards key attempt.job) ~)
  =^  ignored  state  (stop-work key stop)
  =.  failure.operating.state  ~
  $(rows t.rows, moves (weld moves cancels))
::
++  put-work
  |=  [key=entity-key job=work-record]
  ^-  _state
  =.  operating.state  operating.state(jobs (~(put by jobs.operating.state) key job(updated-at now.bol)))
  =/  tracker  (agent-tracker our.bol now.bol observation-view observation-view operating.state)
  =/  version  (~(get by versions.operating.state) key)
  =.  operating.state  (stamp:tracker key %.y %.n ?~(version %.n present.u.version))
  ::  A redirect changes the work row without changing the source.
  =?  operating.state  =(%context kind.key)  (context-index:tracker key operating.state)
  state
::
++  stop-work
  |=  [key=entity-key reason=@tas]
  ^-  (quip card _state)
  =/  job  (~(get by jobs.operating.state) key)
  ?~  job  (fail-action %blocked %work-not-found)
  =/  before  observation-view
  =.  state
    ?+  kind.key  state
      %question
        =/  req  (~(get by questions.state) id.key)
        ?~  req  state
        state(questions (~(put by questions.state) id.key u.req(status %failed, response reason, updated-at now.bol)))
      %change
        =/  req  (~(get by changes.state) id.key)
        ?~  req  state
        state(changes (~(put by changes.state) id.key u.req(status %failed, response reason, updated-at now.bol)))
      %context
        =/  req  (~(get by contexts.state) id.key)
        ?~  req  state
        =.  outstanding-keens.state  (~(del by outstanding-keens.state) id.key)
        state(contexts (~(put by contexts.state) id.key u.req(status %failed, error reason, generation +(generation.u.req), updated-at now.bol)))
      %login
        =/  req  (~(get by logins.state) id.key)
        ?~  req  state
        =/  next  (reset-login u.req %failed (scot %tas reason))
        state(logins (~(put by logins.state) id.key next))
    ==
  =/  tracker  (agent-tracker our.bol now.bol before observation-view operating.state)
  =.  operating.state  (one:tracker key)
  =/  next
    %=  u.job
      execution    ?:(=(%outcome-unknown reason) %blocked %cancelled)
      effect       ?:(=(%outcome-unknown reason) %unknown effect.u.job)
      stop-reason  `reason
      retryable    %.n
    ==
  =.  state  (put-work key next)
  ?:  =(%outcome-unknown reason)  (fail-action %outcome-unknown reason)
  [~ state]
::
++  pending-keys
  |=  kind=?(%question %change)
  ^-  (set entity-key)
  =/  idx  (~(get by read-indexes.operating.state) [kind ~ ~ ~ `%pending])
  ?~  idx  ~
  keys.u.idx
::
::  Check each key once on load. A retry writes by the question's own
::  id, while the tracker uses the map key supplied by the action.
::
++  unindexed-provider-work
  ^-  ?
  =/  questions  (pending-keys %question)
  =/  changes  (pending-keys %change)
  ?|  %+  lien  ~(tap by questions.state)
      |=  [id=@tas q=card-question]
      ?|  !=(id id.q)
          ?&(=(%pending status.q) !(~(has in questions) [%question our.bol %root id]))
      ==
      %+  lien  ~(tap by changes.state)
      |=  [id=@tas c=change-request]
      ?&(=(%pending status.c) !(~(has in changes) [%change our.bol %root id]))
  ==
::
++  provider-work-pending
  ^-  ?
  ?|(scan-provider-history !=(~ (pending-keys %question)) !=(~ (pending-keys %change)))
::
::  +flush: the transport boundary. renew
::  expiring accounts that pending work needs, then start whatever the
::  concurrency bounds allow. each dispatch is its own recorded command.
::
++  flush
  |=  prior=seer-state
  ^-  (quip card _state)
  ?:  (gte receipt-count.operating.state 4.096)  [~ state]
  =^  renewals  state  (start-renewals prior)
  =^  logins  state  dispatch-logins
  =^  provider  state  dispatch-provider-work
  =^  fetches  state  dispatch-fetches
  =^  catalogs  state  dispatch-catalogs
  [:(weld renewals logins provider fetches catalogs) state]
::
++  provider-demand
  |=  provider=ai-provider
  ^-  ?
  ?:  (~(has in catalog-pending.state) provider)  %.y
  ?.  provider-work-pending  %.n
  ?|  %+  lien  ~(tap by questions.state)
      |=([id=@tas q=card-question] ?&(=(%pending status.q) =(provider provider.profile.q)))
      %+  lien  ~(tap by changes.state)
      |=([id=@tas c=change-request] ?&(=(%pending status.c) =(provider provider.profile.c)))
  ==
::
++  account-usable
  |=  provider=ai-provider
  ^-  ?
  =(%usable (account-admission:oa (~(get by accounts.state) provider) now.bol))
::
++  start-renewals
  |=  prior=seer-state
  ^-  (quip card _state)
  =/  providers=(list ai-provider)  ~[%codex %claude]
  =|  moves=(list card)
  |-
  ?~  providers  [moves state]
  =/  provider  i.providers
  =/  slot  (~(get by accounts.state) provider)
  ?~  slot  $(providers t.providers)
  =/  phase  (renewal-state:oa u.slot now.bol)
  ?.  ?&(?=(?(%renew %cooldown) phase) (provider-demand provider))
    $(providers t.providers)
  ?:  =(%cooldown phase)
    ::  arm once on entry or newly pending work. reload has no prior slot.
    ?:  ?&  =(slot (~(get by accounts.prior) provider))
            (provider-demand(state prior) provider)
        ==
      $(providers t.providers)
    =/  route  /seer-renew-cooldown/(scot %tas provider)/(scot %ud serial.renewal.u.slot)
    $(providers t.providers, moves [(wait-card:net route retry-at.renewal.u.slot) moves])
  =/  serial  +(serial.renewal.u.slot)
  =/  deadline  (add now.bol renewal-window:oa)
  =.  accounts.state
    %+  ~(put by accounts.state)  provider
    u.slot(renewal [`[serial deadline] serial retry-at.renewal.u.slot error.renewal.u.slot terminal.renewal.u.slot])
  =/  cards=(list card)
    :~  (iris-card:net /seer-renew/(scot %tas provider)/(scot %ud serial) (refresh-request:oa provider refresh.u.slot))
        (wait-card:net /seer-renew-deadline/(scot %tas provider)/(scot %ud serial) deadline)
    ==
  $(providers t.providers, moves (weld moves cards))
::
++  dispatch-logins
  ^-  (quip card _state)
  =/  rows  ~(tap by logins.state)
  =|  moves=(list card)
  |-
  ?~  rows  [moves state]
  =/  [id=@tas req=login-request]  i.rows
  ?.  =(%pending status.req)  $(rows t.rows)
  =^  cards  state  (system-command [%dispatch-work [%login our.bol %root id]])
  $(rows t.rows, moves (weld moves cards))
::
++  dispatch-provider-work
  ^-  (quip card _state)
  ?.  provider-work-pending  [~ state]
  =/  providers=(list generation-provider)  ~[%codex %claude %toil]
  =|  moves=(list card)
  |-
  ?~  providers  [moves state]
  =/  provider  i.providers
  ::  oldest pending item for this provider, questions and changes alike
  =/  question-rows=(list [at=@da key=entity-key])
    %+  murn  ~(tap by questions.state)
    |=  [id=@tas q=card-question]
    ^-  (unit [at=@da key=entity-key])
    ?.  ?&(=(%pending status.q) =(provider provider.profile.q))  ~
    `[created-at.q [%question our.bol %root id]]
  =/  change-rows=(list [at=@da key=entity-key])
    %+  murn  ~(tap by changes.state)
    |=  [id=@tas c=change-request]
    ^-  (unit [at=@da key=entity-key])
    ?.  ?&(=(%pending status.c) =(provider provider.profile.c))  ~
    `[created-at.c [%change our.bol %root id]]
  =/  pending=(list [at=@da key=entity-key])  (weld question-rows change-rows)
  ?~  pending  $(providers t.providers)
  =/  admission
    ?:  ?=(%toil provider)  %usable
    (account-admission:oa (~(get by accounts.state) provider) now.bol)
  =/  reason=(unit @tas)  ?:(=(%sign-in-required admission) `%sign-in-required ~)
  =.  state
    =/  rows=(list [at=@da key=entity-key])  pending
    |-
    ?~  rows  state
    =/  key  key.i.rows
    =/  job  (~(get by jobs.operating.state) key)
    ?~  job  $(rows t.rows)
    ?:  =(reason stop-reason.u.job)  $(rows t.rows)
    =.  state  (put-work key u.job(stop-reason reason))
    $(rows t.rows, changed.operating.state ~)
  ?.  =(%usable admission)  $(providers t.providers)
  =/  running=?
    ?|  %+  lien  ~(tap by questions.state)
        |=([id=@tas q=card-question] ?&(=(%working status.q) =(provider provider.profile.q)))
        %+  lien  ~(tap by changes.state)
        |=([id=@tas c=change-request] ?&(=(%working status.c) =(provider provider.profile.c)))
    ==
  ?:  running  $(providers t.providers)
  =/  candidates=(list [at=@da key=entity-key])
    %+  sort  pending
    |=([a=[at=@da key=entity-key] b=[at=@da key=entity-key]] (lth at.a at.b))
  =/  cards=(list card)  ~
  =/  started=?  %.n
  |-
  ?:  ?|(started ?=(~ candidates))
    ^$(providers t.providers, moves (weld moves cards))
  =^  more  state  (system-command [%dispatch-work key.i.candidates])
  =/  now-running
    ?-  kind.key.i.candidates
      %question  =/(q (~(get by questions.state) id.key.i.candidates) ?~(q %.n =(%working status.u.q)))
      %change    =/(c (~(get by changes.state) id.key.i.candidates) ?~(c %.n =(%working status.u.c)))
      *          %.n
    ==
  $(candidates t.candidates, cards (weld cards more), started now-running)
::
++  dispatch-fetches
  ^-  (quip card _state)
  =/  running=@ud
    %-  lent
    %+  skim  ~(tap by contexts.state)
    |=([id=@tas s=context-source] ?&(active.s =(%working status.s) =(%web kind.s)))
  =/  pending=(list [at=@da id=@tas])
    %+  sort
      %+  murn  ~(tap by contexts.state)
      |=  [id=@tas s=context-source]
      ?.  ?&(active.s =(%pending status.s) =(%web kind.s))  ~
      `[updated-at.s id]
    |=([a=[at=@da *] b=[at=@da *]] (lth at.a at.b))
  =|  moves=(list card)
  |-
  ?:  ?|(?=(~ pending) (gte running 2))  [moves state]
  =^  cards  state  (system-command [%dispatch-work [%context our.bol %root id.i.pending]])
  =/  source  (~(get by contexts.state) id.i.pending)
  =/  started  ?~(source %.n =(%working status.u.source))
  $(pending t.pending, moves (weld moves cards), running ?:(started +(running) running))
::
++  dispatch-catalogs
  ^-  (quip card _state)
  ?:  (gte receipt-count.operating.state 4.096)  [~ state]
  =/  providers  ~(tap in catalog-pending.state)
  =|  moves=(list card)
  |-
  ?~  providers  [moves state]
  =/  provider  i.providers
  ?:  (~(has by catalog-active.state) provider)  $(providers t.providers)
  ?.  (account-usable provider)  $(providers t.providers)
  =/  slot  (~(got by accounts.state) provider)
  =/  serial  +(catalog-serial.state)
  =/  deadline  (add now.bol ~m1)
  =.  catalog-serial.state  serial
  =.  catalog-pending.state  (~(del in catalog-pending.state) provider)
  =.  catalog-active.state  (~(put by catalog-active.state) provider [serial deadline])
  =/  headers
    [['accept' 'application/json'] (auth-headers:oa provider slot)]
  =/  cards=(list card)
    :~  (iris-card:net /seer-catalog/(scot %tas provider)/(scot %ud serial) (request:net %'GET' (catalog-url:oa provider slot) headers ~))
        (wait-card:net /seer-catalog-deadline/(scot %tas provider)/(scot %ud serial) deadline)
    ==
  $(providers t.providers, moves (weld moves cards))
::
::  +dispatch-work: the recorded transition from queued to running. the
::  handler emits the request itself so the wire and the attempt agree.
::
++  dispatch-work
  |=  key=entity-key
  ^-  (quip card _state)
  ?+  kind.key  (fail-action %blocked %action-not-applicable)
    %question  (dispatch-question id.key)
    %change    (dispatch-change id.key)
    %context   (dispatch-fetch id.key)
    %login     (dispatch-login id.key)
  ==
::
++  dispatch-question
  |=  id=@tas
  ^-  (quip card _state)
  =/  found  (~(get by questions.state) id)
  ?~  found  (fail-action %blocked %work-not-found)
  =/  question  u.found
  ?.  =(%pending status.question)  (fail-action %blocked %work-not-queued)
  =/  error  (question-input-error question)
  ?^  error  (block-question question u.error)
  =/  provider  provider.profile.question
  =/  packet  (need (question-packet question))
  ::  another question may have finished while this one waited
  =/  reusable
    ?.  =(%ask mode.question)  ~
    (find-reusable:memory packet contexts.state evidence.state versions.operating.state learning.state)
  ?^  reusable
    =.  question
      question(status %answered, response text.u.reusable, citations citations.u.reusable, updated-at now.bol)
    =.  reuse-count.learning.state  +(reuse-count.learning.state)
    [~ state(questions (~(put by questions.state) id question))]
  =/  attempt  +(attempt.question)
  =.  question  question(status %working, attempt attempt, updated-at now.bol)
  =.  questions.state  (~(put by questions.state) id question)
  =/  key=entity-key  [%question our.bol %root id]
  ?:  ?=(%toil provider)
    ?.  toil-ready  (block-question question %toil-unavailable)
    (toil-request key attempt packet)
  =/  account  (~(get by accounts.state) provider)
  ?~  account  (block-question question %sign-in-required)
  (provider-request-cards key attempt provider u.account model.profile.question packet)
::
++  dispatch-change
  |=  id=@tas
  ^-  (quip card _state)
  =/  found  (~(get by changes.state) id)
  ?~  found  (fail-action %blocked %work-not-found)
  =/  request  u.found
  ?.  =(%pending status.request)  (fail-action %blocked %work-not-queued)
  =/  provider  provider.profile.request
  =/  account  ?:(?=(%toil provider) ~ (~(get by accounts.state) provider))
  =/  attempt  +(attempt.request)
  =.  changes.state
    (~(put by changes.state) id request(status %working, attempt attempt, packet ~, plan ~, updated-at now.bol))
  ?.  ?:(?=(%toil provider) toil-ready ?=(^ account))
    =/  reason  ?:(?=(%toil provider) %toil-unavailable %sign-in-required)
    =.  changes.state
      (~(put by changes.state) id request(status %failed, attempt attempt, response reason, updated-at now.bol))
    (fail-action %blocked reason)
  =^  ignored  state  (freeze-change-packet id attempt)
  =/  current  (~(got by changes.state) id)
  =/  failure  failure.operating.state
  ?^  failure
    =.  changes.state
      (~(put by changes.state) id current(status %failed, response reason.u.failure, updated-at now.bol))
    [~ state]
  =/  packet  (~(got by packets.evidence.state) (need packet.current))
  =/  key=entity-key  [%change our.bol %root id]
  ?:  ?=(%toil provider)  (toil-request key attempt packet)
  (provider-request-cards key attempt provider (need account) model.profile.request packet)
::
::  Each attempt owns one local conversation. The deadline distinguishes
::  a re-created work ID even when its first attempt reuses a packet.
++  toil-id
  |=  [key=entity-key attempt=@ud packet=(unit @ux) deadline=@da]
  ^-  @t
  (cat 3 'seer-' (scot %uv (sham [epoch.operating.state key attempt packet deadline])))
::
++  toil-wire
  |=  [key=entity-key cid=@t]
  ^-  wire
  /seer-toil/[kind.key]/[id.key]/[cid]
::
++  toil-request
  |=  [key=entity-key attempt=@ud packet=context-packet]
  ^-  (quip card _state)
  =/  deadline  (request-deadline now.bol kind.key)
  =/  cid  (toil-id key attempt `id.packet deadline)
  :_  state
  :~  [%pass (toil-wire key cid) %agent [our.bol %toil] %watch /turns/[cid]]
      (wait-card:net (deadline-wire key attempt) deadline)
  ==
::
++  take-toil
  |=  [kind=?(%question %change) id=@tas cid=@t =sign:agent:gall]
  ^-  (quip card _state)
  =/  key=entity-key  [kind our.bol %root id]
  =/  found  (~(get by jobs.operating.state) key)
  ?~  found  [~ state]
  =/  job  u.found
  ?.  ?&  =(%running execution.job)
          =(`%toil provider.job)
          ?=(^ deadline.job)
          =(cid (toil-id key attempt.job packet.job u.deadline.job))
      ==
    [~ state]
  =/  route  (toil-wire key cid)
  =/  leave=card  [%pass route %agent [our.bol %toil] %leave ~]
  ?:  (provider-deadline-due key)
    (take-deadline kind id attempt.job)
  =/  fail
    |=  reason=@tas
    ^-  (quip card _state)
    =^  moves  state  (fail-provider key attempt.job reason)
    ?:  ?=(?(%kick %watch-ack) -.sign)  [moves state]
    [[leave moves] state]
  ?-  -.sign
    %watch-ack  ?~(p.sign [~ state] (fail %toil-unavailable))
    %poke-ack   ?~(p.sign [~ state] (fail %toil-unavailable))
    %kick       (fail %outcome-unknown)
    %fact
      ?.  =(%toil-turn-event p.cage.sign)  [~ state]
      =/  event  q.q.cage.sign
      ::  Wait for the subscription's empty transcript before sending.
      ::  Toil deduplicates the request ID if the watch is re-established.
      ?:  ?=([%init @] event)
        ?.  =(0 +.event)  (fail %outcome-unknown)
        =/  packet  (~(get by packets.evidence.state) (need packet.job))
        ?~  packet  (fail %packet-unavailable)
        ?^  entries.u.packet  (fail %toil-sources)
        =/  text  (prompt:ev u.packet evidence.state)
        ::  A renewed watch sends the same request ID, not a new invocation.
        =?  state  =(0 invocations.job)
          (put-work key job(invocations 1, checkpoint %provider-started))
        :_  state
        ~[[%pass route %agent [our.bol %toil] %poke %toil-prompt !>([cid text `cid])]]
      ?.  ?=([%turn @ @ @ *] event)  [~ state]
      ?.  =(cid +<.event)  [~ state]
      =/  dat  +>+>.event
      ?:  ?=([%error @] dat)  (fail %provider-error)
      ?:  ?=([%cancel ~] dat)  (fail %cancelled)
      ?.  ?=([%provider *] dat)  [~ state]
      ?.  ?=([%provider @ %text @] dat)  (fail %invalid-provider-output)
      =/  text=@t  +>+.dat
      ?:  (gth (met 3 text) (response-cap kind))  (fail %output-limit)
      =^  moves  state
        ?:  =(%question kind)
          (finish-question (~(got by questions.state) id) text ~)
        (finish-plan (~(got by changes.state) id) text ~)
      [[leave moves] state]
  ==
::
++  provider-request-cards
  |=  $:  key=entity-key
          attempt=@ud
          provider=ai-provider
          account=provider-account
          model=@t
          packet=context-packet
      ==
  ^-  (quip card _state)
  =/  prompt  (prompt:ev packet evidence.state)
  =/  instructions  'You are Seer, a learning assistant. Follow the contract in the user message exactly and return only the JSON object it describes.'
  =/  body
    ?-  provider
      %codex   (responses-body:net model instructions prompt)
      %claude  (messages-body:net model instructions prompt 8.192)
    ==
  =/  headers=header-list:http
    :*  ['content-type' 'application/json']
        ['accept' ?:(=(%codex provider) 'text/event-stream' 'application/json')]
        (auth-headers:oa provider account)
    ==
  =/  req  (request:net %'POST' (generation-url:oa provider account) headers `body)
  :_  state
  :~  (iris-card:net (request-wire key attempt) req)
      (wait-card:net (deadline-wire key attempt) (request-deadline now.bol kind.key))
  ==
::
++  fetch-request
  |=  url=@t
  ^-  request:http
  %:  request:net  %'GET'  url
    :~  ['accept' 'text/html, text/plain;q=0.9, application/xhtml+xml;q=0.9, application/xml;q=0.8, */*;q=0.5']
        ['accept-language' 'en']
        ['user-agent' 'Mozilla/5.0 (compatible; Seer/0.3; +https://github.com/ryjm/seer)']
    ==
    ~
  ==
::
++  dispatch-fetch
  |=  id=@tas
  ^-  (quip card _state)
  =/  found  (~(get by contexts.state) id)
  ?~  found  (fail-action %blocked %work-not-found)
  =/  source  u.found
  ?.  ?&(active.source =(%pending status.source) =(%web kind.source))
    (fail-action %blocked %work-not-queued)
  =/  rejected  (destination-error:net locator.source)
  ?^  rejected
    =.  contexts.state
      (~(put by contexts.state) id source(status %failed, error u.rejected, updated-at now.bol))
    (fail-action %blocked u.rejected)
  =/  attempt  +(attempt.source)
  =.  contexts.state
    (~(put by contexts.state) id source(status %working, attempt attempt, error '', updated-at now.bol))
  =/  key=entity-key  [%context our.bol %root id]
  :_  state
  :~  (iris-card:net (request-wire key attempt) (fetch-request locator.source))
      (wait-card:net (deadline-wire key attempt) (request-deadline now.bol %context))
  ==
::
++  dispatch-login
  |=  id=@tas
  ^-  (quip card _state)
  =/  found  (~(get by logins.state) id)
  ?~  found  (fail-action %blocked %work-not-found)
  =/  req  u.found
  ?.  =(%pending status.req)  (fail-action %blocked %work-not-queued)
  =/  attempt  +(attempt.req)
  =/  deadline  (add now.bol login-window:oa)
  =/  key=entity-key  [%login our.bol %root id]
  ?-    provider.req
      %codex
    =.  logins.state
      (~(put by logins.state) id req(status %working, attempt attempt, inflight `%usercode, deadline `deadline, updated-at now.bol))
    :_  state
    :~  (iris-card:net (login-wire id %usercode attempt) usercode-request:oa)
        (wait-card:net (deadline-wire key attempt) deadline)
    ==
      %claude
    =/  keys  (pkce:oa eny.bol)
    =.  logins.state
      %+  ~(put by logins.state)  id
      %=  req
        status      %challenge
        attempt     attempt
        auth-url    (claude-authorize-link:oa challenge.keys state.keys)
        verifier    verifier.keys
        nonce       state.keys
        inflight    ~
        deadline    `deadline
        updated-at  now.bol
      ==
    :_  state
    ~[(wait-card:net (deadline-wire key attempt) deadline)]
  ==
::
++  active-generation
  |=  [kind=?(%question %change) id=@tas attempt=@ud]
  ^-  (unit $%([%question question=card-question] [%change request=change-request]))
  ?:  =(%question kind)
    =/  found  (~(get by questions.state) id)
    ?~  found  ~
    ?.  ?&(=(%working status.u.found) =(attempt attempt.u.found))  ~
    `[%question u.found]
  =/  found  (~(get by changes.state) id)
  ?~  found  ~
  ?.  ?&(=(%working status.u.found) =(attempt attempt.u.found))  ~
  `[%change u.found]
::
++  fail-provider
  |=  [key=entity-key attempt=@ud reason=@tas]
  ^-  (quip card _state)
  %-  system-command
  ?+  kind.key  !!
    %question  [%fail-card-question id.key attempt reason]
    %change    [%fail-change id.key attempt reason]
  ==
::
++  take-response
  |=  [kind=@tas id=@tas attempt=@ud res=client-response:iris]
  ^-  (quip card _state)
  ?:  =(%context kind)  (take-fetch id attempt res)
  ?.  ?=(?(%question %change) kind)  [~ state]
  =/  active  (active-generation kind id attempt)
  ?~  active  [~ state]
  =/  provider
    ?-  -.u.active
      %question  provider.profile.question.u.active
      %change    provider.profile.request.u.active
    ==
  ?:  ?=(%toil provider)  [~ state]
  =/  key=entity-key  [kind our.bol %root id]
  ?-    -.res
      %progress
    ?.  (gth bytes-read.res (response-cap kind))  [~ state]
    =^  moves  state  (fail-provider key attempt %output-limit)
    [[(cancel-card:net (request-wire key attempt)) moves] state]
      %cancel
    (fail-provider key attempt %unreachable)
      %finished
    ?:  (provider-deadline-due key)  (expire-provider key attempt)
    =/  status  status-code.response-header.res
    =/  whole  (whole-body (response-cap kind) full-file.res)
    ?~  whole  (fail-provider key attempt %output-limit)
    ?.  =(200 status)  (fail-provider key attempt (http-failure status))
    =/  result  (provider-result provider u.whole)
    =/  problem  (result-failure result)
    ?^  problem  (fail-provider key attempt u.problem)
    ?-  -.u.active
      %question  (finish-question question.u.active (need text.result) usage.result)
      %change    (finish-plan request.u.active (need text.result) usage.result)
    ==
  ==
::
++  provider-result
  |=  [provider=ai-provider body=@t]
  ^-  provider-result:net
  ?-  provider
    %codex   (responses-result:net (sse-events:net body))
    %claude  (messages-result:net body)
  ==
::
++  result-failure
  |=  result=provider-result:net
  ^-  (unit @tas)
  ?^  error.result  `%provider-error
  ?:  tool-call.result  `%invalid-provider-output
  ?:  refusal.result  `%provider-refused
  ?.  completed.result  `%invalid-provider-output
  ?~  text.result  `%invalid-provider-output
  ~
::
::  +parse-citations: only citations that name a canonical snapshot
::  reference survive; an invented reference is dropped here and a real
::  one is still checked against the frozen packet before storage.
::
++  parse-citations
  |=  rows=(list json)
  ^-  (unit (list evidence-citation))
  ?:  (gth (lent rows) 32)  ~
  =|  out=(list evidence-citation)
  |-
  ?~  rows  `(flop out)
  =/  row  i.rows
  =/  ref  (get-string:net row 'snapshot_ref')
  =/  start  (get-number:net row 'start')
  =/  end  (get-number:net row 'end')
  =/  quote  (get-string:net row 'quote')
  ?:  |(?=(~ ref) ?=(~ start) ?=(~ end) ?=(~ quote))  $(rows t.rows)
  =/  snapshot  (slaw %ux u.ref)
  ?~  snapshot  $(rows t.rows)
  $(rows t.rows, out [[u.snapshot u.start u.end u.quote] out])
::
++  clean-text
  |=  [value=(unit @t) limit=@ud]
  ^-  (unit @t)
  ?~  value  ~
  =/  trimmed  (crip (trim-tape:oa (trip u.value)))
  ?:  =('' trimmed)  ~
  ?:  (gth (met 3 trimmed) limit)  ~
  ?:  (lien (trip trimmed) |=(ch=@ =(0 ch)))  ~
  `trimmed
::
++  parse-question-output
  |=  [mode=assistant-mode text=@t]
  ^-  (unit [answer=@t title=@t front=@t back=@t citations=(list evidence-citation)])
  =/  jon  (provider-json:net text)
  ?~  jon  ~
  =/  citations  (parse-citations (get-array:net u.jon 'citations'))
  ?~  citations  ~
  =/  answer  (clean-text (get-string:net u.jon 'answer') 60.000)
  ?-    mode
      %ask
    ?~  answer  ~
    `[u.answer '' '' '' u.citations]
      %edit
    =/  title  (clean-text (get-string:net u.jon 'title') 240)
    =/  front  (clean-text (get-string:net u.jon 'front') 16.000)
    =/  back  (clean-text (get-string:net u.jon 'back') 16.000)
    =/  summary  (clean-text ?~(answer (get-string:net u.jon 'summary') answer) 1.200)
    ?:  |(?=(~ title) ?=(~ front) ?=(~ back) ?=(~ summary))  ~
    `[u.summary u.title u.front u.back u.citations]
  ==
::
::  +title-slug: a card identifier derived from a title when the planner
::  leaves card_id empty on a create-card candidate. lowercase ascii
::  letters and digits are kept, every other run becomes one dash.
::
++  title-slug
  |=  title=@t
  ^-  @t
  =/  tap  (trip title)
  =|  out=tape
  =/  dash=?  %.n
  |-
  ?~  tap
    =/  slug  (flop out)
    ?~  slug  ''
    =/  cut=tape
      %+  scag  48
      ^-  tape
      ?:  &((gte i.slug '0') (lte i.slug '9'))  (weld "card-" slug)
      slug
    ?~  cut  ''
    %-  crip
    ?.  =('-' (rear cut))  cut
    (scag (dec (lent cut)) `tape`cut)
  =/  ch  i.tap
  =/  lower  ?:(&((gte ch 'A') (lte ch 'Z')) (add ch 32) ch)
  ?:  ?|(&((gte lower 'a') (lte lower 'z')) &((gte lower '0') (lte lower '9')))
    $(tap t.tap, out [lower out], dash %.n)
  ?:  |(dash ?=(~ out))  $(tap t.tap)
  $(tap t.tap, out ['-' out], dash %.y)
::
++  parse-operation
  |=  row=json
  ^-  (unit state-operation)
  =/  kind-text  (string-or:net row 'kind' '')
  =/  kind  ((soft state-operation-kind) kind-text)
  ?~  kind  ~
  =/  field
    |=  [name=@t rule=?(%optional %present %nonblank)]
    ^-  (unit @t)
    =/  value  (get-string:net row name)
    ?~  value  ?:(=(%optional rule) `'' ~)
    ?:  (gth (met 3 u.value) 16.000)  ~
    ?:  (lien (trip u.value) |=(ch=@ =(0 ch)))  ~
    ?:  ?&(=(%nonblank rule) =('' (crip (trim-tape:oa (trip u.value)))))  ~
    value
  =/  card-required  ?=(?(%create-card %edit-card %delete-card %queue-card) u.kind)
  =/  title-required  ?=(?(%create-stack %rename-stack %create-card %edit-card) u.kind)
  =/  body-rule  ?:(?=(?(%create-card %edit-card) u.kind) %nonblank %optional)
  =/  original-title-required  ?=(?(%rename-stack %delete-stack %edit-card %delete-card %queue-card) u.kind)
  ::  An original is a comparison, not new text. Even a blank side must
  ::  be supplied so that +operation-error can check it byte for byte.
  =/  original-rule  ?:(?=(?(%edit-card %delete-card %queue-card) u.kind) %present %optional)
  =/  stack  (field 'stack_id' %nonblank)
  =/  card  (field 'card_id' ?:(card-required %nonblank %optional))
  =/  title  (field 'title' ?:(title-required %nonblank %optional))
  =?  card  ?&(?=(%create-card u.kind) =(`'' (field 'card_id' %optional)))
    =/  derived  (title-slug (fall title ''))
    ?:(=('' derived) ~ `derived)
  =/  front  (field 'front' body-rule)
  =/  back  (field 'back' body-rule)
  =/  original-title  (field 'original_title' ?:(original-title-required %nonblank %optional))
  =/  original-front  (field 'original_front' original-rule)
  =/  original-back  (field 'original_back' original-rule)
  ?:  ?|  ?=(~ stack)  ?=(~ card)  ?=(~ title)  ?=(~ front)  ?=(~ back)
          ?=(~ original-title)  ?=(~ original-front)  ?=(~ original-back)
      ==
    ~
  =/  stack-id  (@tas u.stack)
  =/  card-id  (@tas u.card)
  ?.  (target-id-valid:effects stack-id =(%create-stack u.kind))  ~
  ?.  ?:(card-required (target-id-valid:effects card-id =(%create-card u.kind)) =('' card-id))  ~
  :-  ~
  :*  u.kind
      stack-id
      card-id
      u.title
      u.front
      u.back
      u.original-title
      u.original-front
      u.original-back
  ==
::
++  parse-plan-output
  |=  [target=change-target text=@t]
  ^-  (unit [summary=@t artifact=@t operations=(list state-operation) citations=(list evidence-citation)])
  =/  jon  (provider-json:net text)
  ?~  jon  ~
  =/  citations  (parse-citations (get-array:net u.jon 'citations'))
  ?~  citations  ~
  =/  summary  (clean-text (get-string:net u.jon 'summary') 2.000)
  ?~  summary  ~
  ?:  =(%desk target)
    =/  artifact  (clean-text (get-string:net u.jon 'artifact') 32.000)
    ?~  artifact  ~
    `[u.summary u.artifact ~ u.citations]
  =/  rows  (get-array:net u.jon 'operations')
  ?:  (gth (lent rows) 64)  ~
  =/  operations=(list state-operation)  ~
  =/  targets=(set @t)  ~
  |-
  ?~  rows  `[u.summary '' (flop operations) u.citations]
  =/  parsed  (parse-operation i.rows)
  ?~  parsed  ~
  =/  ref  (rap 3 (scot %tas stack.u.parsed) '/' (scot %tas card.u.parsed) ~)
  ?:  (~(has in targets) ref)  ~
  $(rows t.rows, operations [u.parsed operations], targets (~(put in targets) ref))
::
++  finish-question
  |=  [question=card-question text=@t usage=(unit @ud)]
  ^-  (quip card _state)
  =/  id  id.question
  =/  attempt  attempt.question
  =/  parsed  (parse-question-output mode.question text)
  ?~  parsed  (system-command [%fail-card-question id attempt %invalid-provider-output])
  =/  citations  (anchor-citations:ev citations.u.parsed evidence.state)
  =^  moves  state
    ?-  mode.question
      %ask   (system-command [%answer-card-question id attempt answer.u.parsed citations usage])
      %edit  (system-command [%apply-card-edit id attempt title.u.parsed front.u.parsed back.u.parsed answer.u.parsed citations usage])
    ==
  =/  after  (~(get by questions.state) id)
  ?.  ?&(?=(^ after) =(%working status.u.after))  [moves state]
  =^  more  state  (system-command [%fail-card-question id attempt %invalid-provider-output])
  [(weld moves more) state]
::
++  finish-plan
  |=  [request=change-request text=@t usage=(unit @ud)]
  ^-  (quip card _state)
  =/  id  id.request
  =/  attempt  attempt.request
  =/  parsed  (parse-plan-output target.request text)
  ?~  parsed  (system-command [%fail-change id attempt %invalid-provider-output])
  =.  citations.u.parsed  (anchor-citations:ev citations.u.parsed evidence.state)
  ?:  ?&(=(%library target.request) ?=(~ operations.u.parsed))
    (system-command [%fail-change id attempt %no-supported-candidate])
  =^  moves  state
    (system-command [%finish-change id attempt summary.u.parsed artifact.u.parsed operations.u.parsed citations.u.parsed usage])
  =/  after  (~(get by changes.state) id)
  ?.  ?&(?=(^ after) =(%working status.u.after))  [moves state]
  =^  more  state  (system-command [%fail-change id attempt %invalid-provider-output])
  [(weld moves more) state]
::
++  take-fetch
  |=  [id=@tas attempt=@ud res=client-response:iris]
  ^-  (quip card _state)
  =/  found  (~(get by contexts.state) id)
  ?~  found  [~ state]
  =/  source  u.found
  ?.  ?&(active.source =(%working status.source) =(attempt attempt.source))  [~ state]
  =/  key=entity-key  [%context our.bol %root id]
  =/  job  (~(get by jobs.operating.state) key)
  =/  current-url  ?~(job locator.source (fall external.u.job locator.source))
  ?-    -.res
      %progress
    ?.  (gth bytes-read.res (response-cap %context))  [~ state]
    =^  moves  state  (system-command [%fail-context-source id attempt %output-limit])
    [[(cancel-card:net (request-wire key attempt)) moves] state]
      %cancel
    (system-command [%fail-context-source id attempt %unreachable])
      %finished
    ?:  ?&(?=(^ job) ?=(^ deadline.u.job) (gte now.bol u.deadline.u.job))
      (system-command [%fail-context-source id attempt %timeout])
    =/  status  status-code.response-header.res
    =/  headers  headers.response-header.res
    =/  whole  (whole-body (response-cap %context) full-file.res)
    ?~  whole  (system-command [%fail-context-source id attempt %output-limit])
    ?:  ?&((gte status 300) (lth status 400))
      =/  location  (header:net headers 'location')
      =/  next-url  ?~(location ~ (resolve-redirect:net current-url u.location))
      ?~  next-url  (system-command [%fail-context-source id attempt %invalid-redirect])
      ?^  (destination-error:net u.next-url)
        (system-command [%fail-context-source id attempt %destination-rejected])
      =/  hops  ?~(job 0 redirects.u.job)
      ?:  (gte hops 5)  (system-command [%fail-context-source id attempt %redirect-limit])
      =?  state  ?=(^ job)  (put-work key u.job(redirects +(hops), external `u.next-url))
      :_  state
      ~[(iris-card:net (request-wire key attempt) (fetch-request u.next-url))]
    ?.  =(200 status)
      (system-command [%fail-context-source id attempt ?:((gte status 500) %provider-unavailable %fetch-failed)])
    =/  raw  u.whole
    =/  text  ?:((is-html:net headers) (html-text:net raw) raw)
    ?:  =('' text)  (system-command [%fail-context-source id attempt %fetch-failed])
    (system-command [%finish-context-source id attempt '' text current-url])
  ==
::
::  +settle-overdue: after a reload, settle every attempt whose deadline
::  passed while no wake could reach the agent. behn keeps the timers, but
::  a suspended agent misses their wakes; the handlers fence by attempt,
::  so a wake that does arrive later changes nothing.
::
++  settle-overdue
  ^-  (quip card _state)
  =|  cards=(list card)
  =/  keens  ~(tap by outstanding-keens.state)
  |-
  ?^  keens
    ?:  (lth now.bol (add at.q.i.keens shared-fetch-window))
      $(keens t.keens)
    =/  id  p.i.keens
    =/  source  (~(get by contexts.state) id)
    ?~  source  $(keens t.keens)
    ::  As on /shared-timeout, track the failed source and its work.
    =/  before  observation-view
    =^  moves  state  (shared-fetch-timeout id generation.u.source)
    =/  tracked
      (track-agent-state our.bol now.bol [%refresh-context-source id] before observation-view operating.state)
    $(keens t.keens, operating.state tracked(changed ~, failure ~), cards (weld moves cards))
  =/  jobs  ~(tap by jobs.operating.state)
  |-
  ?^  jobs
    =/  key=entity-key  p.i.jobs
    =/  job=work-record  q.i.jobs
    ?.  =(%running execution.job)  $(jobs t.jobs)
    ::  Old Iris wires cannot identify the incarnation that sent them.
    ::  Cancel once on upgrade without replaying a possibly charged POST.
    ?:  ?&((lth policy-version.job 2) ?=(?(%question %change %context) kind.key))
      ?:  =(`%toil provider.job)
        =.  jobs.operating.state  (~(put by jobs.operating.state) key job(policy-version 2))
        =/  timer  (wait-card:net (deadline-wire key attempt.job) (need deadline.job))
        $(jobs t.jobs, cards [timer cards])
      =/  old  /seer-request/[kind.key]/[id.key]/(scot %ud attempt.job)
      =^  moves  state
        ?:  =(%context kind.key)
          (system-command [%fail-context-source id.key attempt.job %unreachable])
        (fail-provider key attempt.job %outcome-unknown)
      $(jobs t.jobs, cards [(cancel-card:net old) (weld cards moves)])
    ?.  ?&(?=(^ deadline.job) (gte now.bol u.deadline.job))  $(jobs t.jobs)
    =^  moves  state  (take-deadline kind.key id.key attempt.job)
    $(jobs t.jobs, cards (weld cards moves))
  =/  logins  ~(tap by logins.state)
  |-
  ?^  logins
    =/  req=login-request  q.i.logins
    ?:  ?&(?=(?(%working %challenge) status.req) ?=(^ deadline.req) (gte now.bol u.deadline.req))
      =^  moves  state  (take-deadline %login id.req attempt.req)
      $(logins t.logins, cards (weld cards moves))
    ?:  ?&(=(%codex provider.req) =(%challenge status.req) ?=(^ deadline.req) ?=(~ inflight.req))
      =^  moves  state  (take-login-poll id.req attempt.req)
      $(logins t.logins, cards (weld cards moves))
    ::  Older device polls started the exchange without stamping the
    ::  transition out of challenge. Repair the index, not the request.
    ?.  ?&(=(%codex provider.req) =(%working status.req) =(`%exchange inflight.req))
      $(logins t.logins)
    =/  key=entity-key  [%login our.bol %root id.req]
    =/  row  (~(get by read-summaries.operating.state) key)
    ?.  ?&(?=(^ row) =(`%challenge status.u.row))  $(logins t.logins)
    =/  tracker  (agent-tracker our.bol now.bol observation-view observation-view operating.state)
    =/  fixed  (stamp:tracker key %.y %.n %.y)
    $(logins t.logins, operating.state fixed(changed ~))
  =/  accounts  ~(tap by accounts.state)
  |-
  ?^  accounts
    =/  active  active.renewal.q.i.accounts
    ?.  ?&(?=(^ active) (gte now.bol deadline.u.active))
      $(accounts t.accounts)
    =^  moves  state  (take-renewal-deadline p.i.accounts serial.u.active)
    $(accounts t.accounts, cards (weld cards moves))
  =/  catalogs  ~(tap by catalog-active.state)
  |-
  ?^  catalogs
    ?.  (gte now.bol deadline.q.i.catalogs)  $(catalogs t.catalogs)
    =^  moves  state  (take-catalog-deadline p.i.catalogs serial.q.i.catalogs)
    $(catalogs t.catalogs, cards (weld cards moves))
  =/  browses  ~(tap by remote-manifests.state)
  |-
  ?^  browses
    ?:  !=(0 rev.q.i.browses)  $(browses t.browses)
    =^  moves  state  (remote-manifest-timeout p.i.browses)
    $(browses t.browses, cards (weld cards moves))
  [cards state]
::
::  Recreating a deleted question or change can reuse its attempt
::  number. A wake for the old record must not stop a newer request.
::
++  provider-deadline-due
  |=  key=entity-key
  ^-  ?
  =/  job  (~(get by jobs.operating.state) key)
  ?~  job  %.n
  ?&(?=(^ deadline.u.job) (gte now.bol u.deadline.u.job))
::
::  Expiry has the same outcome whichever event arrives first. Only
::  a timer may cancel the outstanding request, not a finished reply.
::
++  expire-provider
  |=  [key=entity-key attempt=@ud]
  ^-  (quip card _state)
  (fail-provider key attempt %timeout)
::
++  take-deadline
  |=  [kind=@tas id=@tas attempt=@ud]
  ^-  (quip card _state)
  ?+    kind  [~ state]
      ?(%question %change)
    ?~  (active-generation kind id attempt)  [~ state]
    =/  key=entity-key  [kind our.bol %root id]
    ?.  (provider-deadline-due key)  [~ state]
    =^  moves  state  (expire-provider key attempt)
    [(weld (cancel-cards key attempt) moves) state]
      %context
    =/  found  (~(get by contexts.state) id)
    ?~  found  [~ state]
    ?.  ?&(active.u.found =(%working status.u.found) =(attempt attempt.u.found))  [~ state]
    =/  key=entity-key  [%context our.bol %root id]
    =^  moves  state  (system-command [%fail-context-source id attempt %timeout])
    [(weld (cancel-cards key attempt) moves) state]
      %login
    =/  found  (~(get by logins.state) id)
    ?~  found  [~ state]
    ?.  ?&(?=(?(%working %challenge) status.u.found) =(attempt attempt.u.found))  [~ state]
    ::  a new sign-in under this id restarts the attempts, so the timer
    ::  of an earlier one can name this attempt; only this sign-in's own
    ::  deadline expires it
    ::
    ?.  ?&(?=(^ deadline.u.found) (gte now.bol u.deadline.u.found))  [~ state]
    (system-command [%fail-login id attempt %expired])
  ==
::
++  mark-unknown
  |=  [key=entity-key reason=@tas]
  ^-  _state
  =/  job  (~(get by jobs.operating.state) key)
  ?~  job  state
  (put-work key u.job(effect %unknown, stop-reason `reason))
::
::  sign-in responses
::
++  take-login-response
  |=  [id=@tas step=@tas attempt=@ud res=client-response:iris]
  ^-  (quip card _state)
  =/  found  (~(get by logins.state) id)
  ?~  found  [~ state]
  =/  req  u.found
  ?.  =(attempt attempt.req)  [~ state]
  ?:  ?=(?(%done %failed %pending) status.req)  [~ state]
  ?.  =(`step inflight.req)  [~ state]
  ::  A saved, already outstanding %poll still uses its original wire.
  =?  step  =(step (login-poll-step req))  %poll
  ?-    -.res
      %progress
    ?.  (gth bytes-read.res (response-cap %login))  [~ state]
    (system-command [%fail-login id attempt %denied])
      %cancel
    =.  logins.state  (~(put by logins.state) id req(inflight ~))
    (system-command [%fail-login id attempt %unreachable])
      %finished
    =.  logins.state  (~(put by logins.state) id req(inflight ~))
    ::  The exchange can finish before the overdue timer is delivered.
    ::  Clear inflight first: a finished request cannot be cancelled.
    ?:  ?&(?=(^ deadline.req) (gte now.bol u.deadline.req))
      (system-command [%fail-login id attempt %expired])
    =/  status  status-code.response-header.res
    =/  whole  (whole-body (response-cap %login) full-file.res)
    ?~  whole  (system-command [%fail-login id attempt %denied])
    =/  body  u.whole
    ?+    step  [~ state]
        %usercode
      ?.  =(%working status.req)  [~ state]
      ?.  =(200 status)
        =/  lowered  (trip (lower:net body))
        =/  reason=@tas
          ?:  ?|(!=(~ (find "disabled" lowered)) !=(~ (find "not enabled" lowered)))  %device-auth-disabled
          ?:  (gte status 500)  %unreachable
          %denied
        (system-command [%fail-login id attempt reason])
      =/  parsed  (parse-usercode:oa body)
      ?~  parsed  (system-command [%fail-login id attempt %invalid-login-challenge])
      (system-command [%post-login-challenge id attempt codex-device-page:oa user-code.u.parsed device-id.u.parsed interval.u.parsed])
        %poll
      ?.  =(%challenge status.req)  [~ state]
      =/  outcome  (parse-poll:oa status body)
      ?-    -.outcome
          %pending
        =/  next  req(inflight ~, updated-at now.bol)
        =.  logins.state  (~(put by logins.state) id next)
        :_  state
        ~[(login-poll-wait next)]
          %failed
        (system-command [%fail-login id attempt reason.outcome])
          %code
        =/  before  observation-view
        =.  logins.state  (~(put by logins.state) id (exchange-login req))
        =/  tracker  (agent-tracker our.bol now.bol before observation-view operating.state)
        =.  operating.state  (one:tracker [%login our.bol %root id])
        :_  state
        ~[(iris-card:net (login-wire id %exchange attempt) (codex-exchange-request:oa code.outcome verifier.outcome))]
      ==
        %exchange
      ?.  =(%working status.req)  [~ state]
      ?.  =(200 status)
        (system-command [%fail-login id attempt ?:((gte status 500) %unreachable %denied)])
      =/  granted  (parse-token-response:oa provider.req now.bol body)
      ?~  granted  (system-command [%fail-login id attempt %invalid-login-challenge])
      ::  only this response owns the working attempt. finish it under
      ::  the same admission as the validated account import.
      %-  system-command(login-exchange `[id attempt])
      :*  %import-account
          provider.req
          %oauth
          access.u.granted
          refresh.u.granted
          ?:(=('' account.u.granted) label.u.granted account.u.granted)
          expires.u.granted
          scopes.u.granted
      ==
    ==
  ==
::
++  take-login-poll
  |=  [id=@tas attempt=@ud]
  ^-  (quip card _state)
  =/  found  (~(get by logins.state) id)
  ?~  found  [~ state]
  =/  req  u.found
  ?.  ?&(=(%challenge status.req) =(attempt attempt.req) =(%codex provider.req) !=('' device-id.req))
    [~ state]
  ?:  ?&(?=(^ deadline.req) (gte now.bol u.deadline.req))
    (system-command [%fail-login id attempt %expired])
  ?^  inflight.req  [~ state]
  ?:  (lth now.bol (login-poll-due req))  [~ state]
  =/  step  (login-poll-step req)
  =.  logins.state  (~(put by logins.state) id req(inflight `step))
  :_  state
  ~[(iris-card:net (login-wire id step attempt) (poll-request:oa device-id.req user-code.req))]
::
::  renewal responses
::
++  take-renewal
  |=  [provider=ai-provider serial=@ud res=client-response:iris]
  ^-  (quip card _state)
  =/  slot  (~(get by accounts.state) provider)
  ?~  slot  [~ state]
  ?.  ?&(?=(^ active.renewal.u.slot) =(serial serial.u.active.renewal.u.slot))  [~ state]
  ?-    -.res
      %progress
    ?.  (gth bytes-read.res (response-cap %login))  [~ state]
    =^  moves  state  (system-command [%fail-renewal provider serial %renewal-failed %.n])
    [[(cancel-card:net /seer-renew/(scot %tas provider)/(scot %ud serial)) moves] state]
      %cancel
    (system-command [%fail-renewal provider serial %renewal-failed %.n])
      %finished
    =/  status  status-code.response-header.res
    =/  grant
      ?.  =(200 status)  ~
      =/  whole  (whole-body (response-cap %login) full-file.res)
      ?~  whole  ~
      (parse-token-response:oa provider now.bol u.whole)
    ?^  grant
      (system-command [%rotate-account provider serial access.u.grant refresh.u.grant expires.u.grant])
    ?:  (gte now.bol deadline.u.active.renewal.u.slot)
      (system-command [%fail-renewal provider serial %renewal-timeout %.n])
    =/  terminal  ?|(=(400 status) =(401 status) =(403 status))
    (system-command [%fail-renewal provider serial ?:(terminal %renewal-terminal %renewal-failed) terminal])
  ==
::
++  take-renewal-deadline
  |=  [provider=ai-provider serial=@ud]
  ^-  (quip card _state)
  =/  slot  (~(get by accounts.state) provider)
  ?~  slot  [~ state]
  ?.  ?&(?=(^ active.renewal.u.slot) =(serial serial.u.active.renewal.u.slot))  [~ state]
  ::  Clearing the slot resets its serial, not outstanding Behn waits.
  ?.  (gte now.bol deadline.u.active.renewal.u.slot)  [~ state]
  =^  moves  state  (system-command [%fail-renewal provider serial %renewal-timeout %.n])
  [[(cancel-card:net /seer-renew/(scot %tas provider)/(scot %ud serial)) moves] state]
::
::  catalog responses
::
++  catalog-profiles
  |=  [provider=ai-provider rows=(list [slug=@t label=@t])]
  ^-  (list assistant-model)
  ::  A long API catalog can list the preferred model beyond the profile limit.
  =?  rows  ?&(=(%codex provider) (gth (lent rows) 128))
    =/  groups  (skid rows |=([slug=@t *] =(preferred-codex-model slug)))
    (weld p.groups q.groups)
  %+  murn  (scag 128 rows)
  |=  [slug=@t label=@t]
  ^-  (unit assistant-model)
  =/  clean=tape
    %+  turn  (cass (trip slug))
    |=  ch=@
    ?:(?|(&((gte ch 'a') (lte ch 'z')) &((gte ch '0') (lte ch '9')) =(ch '-')) ch '-')
  ?~  clean  ~
  =/  id  (slaw %tas (crip (weld (trip (scot %tas provider)) (weld "-" clean))))
  ?~  id  ~
  =/  lowered  (cass (trip slug))
  =/  role=omp-role
    ?:  ?|(!=(~ (find "sol" lowered)) !=(~ (find "haiku" lowered)) !=(~ (find "mini" lowered)) !=(~ (find "spark" lowered)))  %smol
    ?:  ?|(!=(~ (find "luna" lowered)) !=(~ (find "opus" lowered)) !=(~ (find "fable" lowered)))  %slow
    %default
  =/  selector  (rap 3 ?:(=(%codex provider) 'openai-codex/' 'anthropic/') slug ~)
  :-  ~
  :*  u.id
      provider
      role
      selector
      slug
      label
      ''
      'catalog'
      now.bol
  ==
::
::  A refresh request acknowledges queuing. Its asynchronous result has
::  its own system receipt, identifiable by provider and attempt, without
::  keeping provider response bodies or changing the original receipt.
::
++  settle-catalog
  |=  [provider=ai-provider serial=@ud result=(each (list assistant-model) @tas)]
  ^-  (quip card _state)
  =.  catalog-active.state  (~(del by catalog-active.state) provider)
  =/  act=action
    ?:  ?=(%& -.result)  [%replace-assistant-models provider 'catalog' p.result]
    [%refresh-catalog provider]
  =/  id  (crip "catalog-{(trip provider)}-{(scow %ud serial)}-{(trip (local-operation act))}")
  =/  cmd  (make-command epoch.operating.state id act)
  ?:  ?=(%& -.result)
    (apply-command(system-authorized %.y, operator-authorized %.y) cmd)
  ?:  (~(has by receipts.operating.state) [epoch.cmd id])  [~ state]
  =/  receipt=operation-receipt
    %*  .  *operation-receipt
      epoch       epoch.cmd
      id          id
      digest      digest.cmd
      submission  submission.cmd
      action      %refresh-catalog
      status      %blocked
      reason      p.result
      effect      %none
      authority   %system
      attempt     `serial
      revision    revision.operating.state
      at          now.bol
    ==
  (retain-receipt receipt ~)
::
++  take-catalog
  |=  [provider=ai-provider serial=@ud res=client-response:iris]
  ^-  (quip card _state)
  =/  active  (~(get by catalog-active.state) provider)
  ?~  active  [~ state]
  ?.  =(serial serial.u.active)  [~ state]
  ?-    -.res
      %progress
    ?.  (gth bytes-read.res 1.048.576)  [~ state]
    =^  moves  state  (settle-catalog provider serial [%| %catalog-too-large])
    [[(cancel-card:net /seer-catalog/(scot %tas provider)/(scot %ud serial)) moves] state]
      %cancel
    (settle-catalog provider serial [%| %catalog-cancelled])
      %finished
    ?:  (gte now.bol deadline.u.active)  (settle-catalog provider serial [%| %catalog-timeout])
    ?.  =(200 status-code.response-header.res)  (settle-catalog provider serial [%| %catalog-http-error])
    =/  whole  (whole-body 1.048.576 full-file.res)
    ?~  whole  (settle-catalog provider serial [%| %catalog-too-large])
    =/  body  u.whole
    =/  rows
      ?-  provider
        %codex   (codex-catalog:net body)
        %claude  (claude-catalog:net body)
      ==
    =/  profiles  (catalog-profiles provider rows)
    ?~  profiles  (settle-catalog provider serial [%| %invalid-model-catalog])
    (settle-catalog provider serial [%& profiles])
  ==
::
::  Replacing a usable account fences work admitted under its credentials.
::  Signing out pauses the queue until the next sign-in.
::
++  cancel-account-requests
  |=  [provider=ai-provider slot=(unit provider-account) replacing=?]
  ^-  (quip card _state)
  =/  cancels=(list card)
    ?~  slot  ~
    ?~  active.renewal.u.slot  ~
    ~[(cancel-card:net /seer-renew/(scot %tas provider)/(scot %ud serial.u.active.renewal.u.slot))]
  =?  questions.state  replacing
    %-  ~(run by questions.state)
    |=  q=card-question
    ?.  ?&(=(%pending status.q) =(provider provider.profile.q))  q
    q(status %failed, response 'account-changed', updated-at now.bol)
  =?  changes.state  replacing
    %-  ~(run by changes.state)
    |=  c=change-request
    ?.  ?&(=(%pending status.c) =(provider provider.profile.c))  c
    c(status %failed, response 'account-changed', updated-at now.bol)
  ::  the exchange imports its own grant before finishing the login.
  =^  cancels  state
    ?:  ?|(?=(~ slot) system-authorized)  [cancels state]
    =/  rows  ~(val by logins.state)
    |-  ^-  (quip card _state)
    ?~  rows  [cancels state]
    =/  req  i.rows
    ?.  ?&(=(provider provider.req) ?=(?(%pending %working %challenge) status.req))
      $(rows t.rows)
    =/  next  (reset-login req %failed 'account-changed')
    =.  logins.state  (~(put by logins.state) id.req next)
    $(rows t.rows, cancels (weld (login-cancel-cards req) cancels))
  =/  active  (~(get by catalog-active.state) provider)
  ?~  active  [cancels state]
  =.  catalog-active.state  (~(del by catalog-active.state) provider)
  [[(cancel-card:net /seer-catalog/(scot %tas provider)/(scot %ud serial.u.active)) cancels] state]
::
++  take-catalog-deadline
  |=  [provider=ai-provider serial=@ud]
  ^-  (quip card _state)
  =/  active  (~(get by catalog-active.state) provider)
  ?~  active  [~ state]
  ?.  =(serial serial.u.active)  [~ state]
  =^  moves  state  (settle-catalog provider serial [%| %catalog-timeout])
  [[(cancel-card:net /seer-catalog/(scot %tas provider)/(scot %ud serial)) moves] state]
::
++  serve-shared-manifest
  ^-  (quip card _state)
  :_  state
  :~  [%give %fact ~ %noun !>([%0 shared-manifest])]
      [%give %kick ~ ~]
  ==
::
++  serve-shared-file
  |=  pax=path
  ^-  (quip card _state)
  =/  entry  (~(get by shared-context.state) pax)
  ?~  entry  ~|(%shared-file-not-listed !!)
  =/  file  (read-shared-file pax)
  ?~  file  ~|(%shared-file-unreadable !!)
  :_  state
  :~  [%give %fact ~ %noun !>([%1 label.u.entry mark.u.entry u.file])]
      [%give %kick ~ ~]
  ==
::
++  fail-shared-fetch
  |=  [id=@tas msg=@t]
  ^-  (quip card _state)
  =.  outstanding-keens.state
    (~(del by outstanding-keens.state) id)
  =/  maybe-source  (~(get by contexts.state) id)
  ?~  maybe-source  [~ state]
  =/  source  u.maybe-source
  ?.  ?&(active.source =(%pending status.source))  [~ state]
  =.  status.source  %failed
  =.  error.source  msg
  =.  updated-at.source  now.bol
  =.  contexts.state  (~(put by contexts.state) id source)
  [~ state]
::
++  leave-shared-fetch
  |=  [id=@tas generation=@ud who=@p]
  ^-  card
  [%pass [%shared-fetch id (scot %ud generation) ~] %agent [who %seer] %leave ~]
::
++  decode-shared-file
  |=  =cage
  ^-  (unit acquired-context)
  ?.  =(%noun p.cage)  ~
  =/  current  ((soft ,[%1 @t @tas acquired=acquired-context]) q.q.cage)
  ?^  current  `acquired.u.current
  ::  Earlier publishers sent the full text without a Clay revision.
  =/  legacy  ((soft ,[%0 @t @tas content=@t]) q.q.cage)
  ?~  legacy  ~
  `[content.u.legacy %full ~]
::
++  take-shared-fetch
  |=  [id=@tas =cage]
  ^-  (quip card _state)
  =/  maybe-source  (~(get by contexts.state) id)
  ?~  maybe-source  [~ state]
  =/  source  u.maybe-source
  ?.  ?&(active.source =(%pending status.source))  [~ state]
  =/  keen  (~(get by outstanding-keens.state) id)
  ?~  keen  [~ state]
  ?.  =(src.bol who.u.keen)  [~ state]
  ?:  (gte now.bol (add at.u.keen shared-fetch-window))
    (shared-fetch-timeout id generation.source)
  ::  The first reply ends the read even if the publisher never kicks.
  =^  cards  state
    =/  file  (decode-shared-file cage)
    ?~  file
      (fail-shared-fetch id 'That ship sent an unexpected reply.')
    ?.  (valid-shared-file u.file)
      %+  fail-shared-fetch  id
      'The shared file is empty or larger than 128 KB.'
    =.  outstanding-keens.state
      (~(del by outstanding-keens.state) id)
    (accept-context source content.u.file %full locator.source origin-revision.u.file %shared-clay)
  [[(leave-shared-fetch id generation.source who.u.keen) cards] state]
::
++  shared-fetch-timeout
  |=  [id=@tas generation=@ud]
  ^-  (quip card _state)
  =/  keen  (~(get by outstanding-keens.state) id)
  ?~  keen  [~ state]
  =^  cards  state
    (fail-shared-fetch id 'Timed out waiting for that ship to reply.')
  [[(leave-shared-fetch id generation who.u.keen) cards] state]
::
++  fetch-remote-manifest
  |=  who=@p
  ^-  (quip card _state)
  =/  deadline  (manifest-deadline who)
  ?:  ?&(?=(^ deadline) (lth now.bol u.deadline))
    [~ state]
  =.  remote-manifests.state
    (~(put by remote-manifests.state) who [0 now.bol ~])
  :_  state
  ::  The previous timer may not have arrived yet. Release its watch
  ::  before opening the same wire again.
  %+  weld  ?~(deadline ~ ~[(leave-manifest who)])
  ^-  (list card)
  :~  :*  %pass  [%shared-manifest (scot %p who) ~]  %agent  [who %seer]
          %watch  /shared-context
      ==
      :*  %pass
          [%shared-manifest-timeout (scot %p who) ~]
          %arvo
          %b
          %wait
          (add now.bol manifest-window)
      ==
  ==
::
++  manifest-window  ~s45
::
++  manifest-deadline
  |=  who=@p
  ^-  (unit @da)
  =/  existing  (~(get by remote-manifests.state) who)
  ?~  existing  ~
  ?.  ?&(=(0 rev.u.existing) !=(*@da at.u.existing))  ~
  `(add at.u.existing manifest-window)
::
++  leave-manifest
  |=  who=@p
  ^-  card
  [%pass [%shared-manifest (scot %p who) ~] %agent [who %seer] %leave ~]
::
++  fail-remote-manifest
  |=  who=@p
  ^-  (quip card _state)
  ?~  (manifest-deadline who)  [~ state]
  =.  remote-manifests.state
    (~(put by remote-manifests.state) who [0 *@da ~])
  [~ state]
::
::  +take-remote-manifest: the answer to a browse, taken once. the
::  serving ship kicks after one fact, but one that keeps the watch open
::  could replace what we hold whenever it likes, so the first manifest
::  after a browse is kept and the subscription is left
::
++  take-remote-manifest
  |=  [who=@p =cage]
  ^-  (quip card _state)
  =/  deadline  (manifest-deadline who)
  ?~  deadline  [~ state]
  ?:  (gte now.bol u.deadline)  (remote-manifest-timeout who)
  =/  leave  (leave-manifest who)
  =/  payload
    ?.  =(%noun p.cage)  ~
    ((soft ,[%0 entries=(list manifest-entry)]) q.q.cage)
  ?~  payload
    =^  cards  state  (fail-remote-manifest who)
    [[leave cards] state]
  ::  rev 1 is a complete result. only a truncated result carries its count.
  =/  total  (lent entries.u.payload)
  =.  remote-manifests.state
    %+  ~(put by remote-manifests.state)  who
    [?:((gth total 500) total 1) now.bol (scag 500 entries.u.payload)]
  [~[leave] state]
::
++  remote-manifest-timeout
  |=  who=@p
  ^-  (quip card _state)
  =/  deadline  (manifest-deadline who)
  ?.  ?&(?=(^ deadline) (gte now.bol u.deadline))  [~ state]
  =^  cards  state  (fail-remote-manifest who)
  [[(leave-manifest who) cards] state]
::
++  peer-seertile
  ^-  (quip card _state)
  :_  state
  [%give %fact ~ %json !>((make-tile-json all-reviews))]~
::
++  peer-stack
  |=  stack-name=@tas
  ^-  (quip card _state)
  =/  =stack  (~(got by stacks.state) stack-name)
  ::  Empty paths reply to this watcher alone.
  =?  stack  !=(our.bol src.bol)  (shared-stack stack)
  :_  state
  [%give %fact ~ %seer-stack !>(stack)]~
::
++  apply-remote-delta
  |=  [who=@p name=@tas del=primary-delta]
  ^-  (quip card _state)
  =/  key  [who name]
  ?.  (~(has by stack-subs.state) key)  [~ state]
  ?+  del  [~ state]
      [%update-stack * *]
    ?.  =(who who.del)  [~ state]
    (handle-import-stack who name data.del)
  ::
      [%delete-stack * *]
    ?.  &(=(who who.del) =(name stack.del))  [~ state]
    =.  stack-subs.state  (~(del by stack-subs.state) key)
    =<  abet
    =.  ..emit  (emit-local del)
    (emit [%pass /import/(scot %p who)/[name] %agent [who %seer] %leave ~])
  ==
::
::  recover missed review wakes on load and publish the final queue once
::
++  requeue-overdue-reviews
  ^-  (quip card _state)
  =<  abet
  =/  before  observation-view
  =/  rows  ~(val by stacks.state)
  |-
  ?~  rows  ?~(cards this update-review:stack-emit)
  =/  stk  i.rows
  =/  added=items
    %-  ~(rep by items.stk)
    |=  [[id=@tas =item] queued=items]
    ::  older copies kept the publisher's slot for a local card.
    ::  leave slots naming other cards alone.
    ::
    =/  slot  (~(get by review-items.stk) id)
    ?^  slot
      ?.  ?&  =([our.bol id] [author.content.item name.item])
              =(id name.u.slot)
              !=(our.bol author.content.u.slot)
          ==
        queued
      (~(put by queued) id item)
    ?~  last-review.item  queued
    ?:  (lth now.bol (add u.last-review.item interval.learn.item))  queued
    (~(put by queued) id item)
  ?:  =(~ added)  $(rows t.rows)
  =/  due  (~(uni by review-items.stk) added)
  =.  ..emit  (~(save-stack stack-emit stk(review-items due)) %.n)
  =.  operating.state
    %-  ~(rep by added)
    |=  [[id=@tas *] control=_operating.state]
    (track-agent-state our.bol now.bol [%raise-item our.bol name.stk id] before observation-view control)
  $(rows t.rows)
::
++  wake
  |=  =wire
  ^-  (quip card _state)
  ?+  wire
    [~ state]
      [%review-schedule @ @ @ ~]
    =/  item
      %+  biff
        (~(get by stacks) i.t.wire)
      |=(=stack (~(get by items.stack) i.t.t.wire))
    ?~  item  [~ state]
    ::  an answer since this timer was set scheduled a different review;
    ::  only the timer for the newest answer admits the card
    ::
    =/  due  (bind last-review.u.item |=(at=@da (add at interval.learn.u.item)))
    ?.  &(?=(^ due) =(due (slaw %da i.t.t.t.wire)))
      [~ state]
    =<  abet
    %.  u.item
    %~  add-review-item  stack-emit  (~(got by stacks) i.t.wire)
  ==
::
++  poke-noun
  |=  a=*
    ^-  (quip card _state)
    ?.  ?&(=(src.bol our.bol) operator-authorized)
      [~ state]
    ?+  a
      [~ state]
        %print-json
      ~&  >  state+state-to-json
      [~ state]
        [%import-account @ @]
      ::  :seer &noun [%import-account %codex 'pasted credentials or key']
      =/  provider=(unit ai-provider)  ((soft ai-provider) +<.a)
      =/  text=@t  `@t`+>.a
      ?~  provider  [~ state]
      =/  parsed  (parse-pasted:oa u.provider now.bol text)
      ?~  parsed  [~ state]
      =/  act=action
        [%import-account u.provider method.u.parsed access.u.parsed refresh.u.parsed account.u.parsed expires.u.parsed scopes.u.parsed]
      (apply-command (make-command epoch.operating.state (local-operation act) act))
        [%clear-account @]
      =/  provider=(unit ai-provider)  ((soft ai-provider) +.a)
      ?~  provider  [~ state]
      =/  act=action  [%clear-account u.provider]
      (apply-command (make-command epoch.operating.state (local-operation act) act))
        [%refresh-catalog @]
      =/  provider=(unit ai-provider)  ((soft ai-provider) +.a)
      ?~  provider  [~ state]
      =/  act=action  [%refresh-catalog u.provider]
      (apply-command (make-command epoch.operating.state (local-operation act) act))
    ==
::
++  handle-import-stack
  |=  [who=@p name=@tas =stack]
  ^-  (quip card _state)
  ::  A replacement snapshot or delta must match the subscription
  ::  before it can update the cache or reach the local feed.
  ?.  ?&(?=(%.y -.info.stack) =(who owner.p.info.stack) =(name name.stack))
    [~ state]
  ?.  ?&((item-names-match items.stack) (item-names-match review-items.stack))
    [~ state]
  =<  abet
  ~(add-stack-subs stack-emit stack)
::
++  state-to-json
  ^-  json
  =/  reviews  all-reviews
  =/  revision  (head-revision reviews)
  %-  pairs:enjs:format
  :~  :+  %pubs
        %o
      %+  roll  ~(tap by stacks.state)
      |=  [[nom=@tas stack=stack] out=(map @t json)]
      %+  ~(put by out)
        nom
      (total-build-to-json stack)
  ::
      :+  %subs
        %o
      %-  ~(rep by stack-subs.state)
      |=  $:  [[who=@p nom=@tas] stack=stack]
              out=(map @t [%o (map @t json)])
          ==
      =/  shp=@t  (rsh [3 1] (scot %p who))
      ?:  (~(has by out) shp)
        %+  ~(put by out)
          shp
        :-  %o
        %+  ~(put by +:(~(got by out) shp))
          nom
        (total-build-to-json stack)
      %+  ~(put by out)
        shp
      :-  %o
      (my [nom (total-build-to-json stack)] ~)
  ::
      :+  %review
        %a
      %+  turn  reviews  review-to-json
  ::  what a conditional answer to the first review card cites
  ::
      [%head-revision ?~(revision ~ s+u.revision)]
  ==
::
++  make-tile-json
  |=  reviews=(list review)
  ^-  json
  %-  pairs:enjs:format
  :~  review+(numb:enjs:format (lent reviews))
  ==
::
::  +all-reviews: the review queue. rwkv order while +live-predictions
::  has scores, else sm-2.
::
++  all-reviews
  ^-  (list review)
  =/  r  (live-predictions |.((live-head live-revlog)))
  ?~  r  sm2-reviews
  (rwkv-queue rwkv.state u.r (review-cards %all) sm2-reviews)
::
::  +head-revision: the revision of the first card in .reviews, the
::  review head; ~ when nothing is due. the review page and
::  /seer/stacks.json return it with the card they show, and a
::  conditional answer cites it (+answer-refusal).
::
++  head-revision
  |=  reviews=(list review)
  ^-  (unit @t)
  ?~  reviews  ~
  `(review-revision i.reviews)
::
::  +review-revision: one opaque value for the card a review page shows
::  for .rev and for what grading it would change. it hashes the
::  idempotency epoch, which a reinstall renews; the card's row where
::  it is read (our stack, else the followed one), which is what the
::  page renders and the answer grades; the card's version there; that
::  stack's title; and the number of answers logged. counters restart
::  with a fresh agent and a malformed row can be written under another
::  card's name, so the row itself is hashed, not only its version. an
::  edit, a grade, a rename, an update to a followed stack or a
::  reinstall changes it; so does every answer, which need not change a
::  followed card. a revision therefore admits at most one answer.
::
++  review-revision
  |=  rev=review
  ^-  @t
  =/  found  (context-stack who.rev stack.rev)
  %+  scot  %uv
  %-  sham
  :*  epoch.operating.state
      rev
      (bind found |=(=stack (~(get by items.stack) item.rev)))
      (~(get by versions.operating.state) [%card who.rev stack.rev item.rev])
      (bind found stack-title)
      next-review-id.state
  ==
::
++  prediction-wait
  |=  at=@da
  ^-  card
  (wait-card:net /rwkv-expiry/(scot %da at) (add at rwkv-max-age))
::
::  A replacement batch can have the same head and artifact. Only
::  expire the batch that scheduled this wake, once.
::
++  expire-predictions
  |=  stamp=@ta
  ^-  (quip card _state)
  =/  pred  predictions.state
  ?~  pred  [~ state]
  ?.  ?&  =(stamp (scot %da computed-at.u.pred))
          (gte now.bol (add computed-at.u.pred rwkv-max-age))
      ==
    [~ state]
  =.  predictions.state  ~
  ?.  ?&(enabled.rwkv.state =(`head.u.pred (live-head live-revlog)))  [~ state]
  =<  abet  update-review
::
::  +live-predictions: the stored scores while rwkv is on and they are
::  fresh: made by the configured artifact less than +rwkv-max-age ago,
::  from the replay input .top names now. the queue and the /x/rwkv
::  scry both read freshness here. .top runs only when every cheaper
::  check passes, since it replays the whole review log.
::
++  live-predictions
  |=  top=(trap (unit @ud))
  ^-  (unit (map card-key @rd))
  =/  pred  predictions.state
  ?~  pred  ~
  ?.  ?&  enabled.rwkv.state
          =(`artifact.u.pred artifact-hash.rwkv.state)
          (lth now.bol (add computed-at.u.pred rwkv-max-age))
          =(`head.u.pred $:top)
      ==
    ~
  `r.u.pred
::
::  +live-revlog: the answers the rwkv replay uses, in id order: those of
::  the live incarnation of each card in our stacks, as the fork's
::  history query keeps only answers of cards that still exist. an
::  incarnation starts at its card's last %learn answer, the first
::  answer of a new or reset item, and is live while the item's
::  last-review is that incarnation's newest answer. a deleted card has
::  no live answers, and a card recreated under its name has none until
::  its own first answer. the full history stays in .review-log.
::
::    one pass, newest answer first: a card's newest answer decides
::    whether its incarnation is live, and .open keeps taking that card's
::    older answers until its %learn. only cards with answers are looked
::    up, so the cost follows the log, not the library.
::
++  live-revlog
  ^-  (list [id=@ud ev=review-event])
  ::  +tap:in walks the tree right to left, just like +bap:revlog-on.
  ::  It needs no key comparisons and has a native jet.
  ::
  =/  log  ~(tap in review-log.state)
  =|  open=(map card-key ?)
  =|  out=(list [id=@ud ev=review-event])
  ::  no step here can crash: skip the trace hint each would push
  ::
  !.
  |-  ^+  out
  ?~  log  out
  =/  [id=@ud ev=review-event]  i.log
  =/  run  (~(get by open) key.ev)
  ?^  run
    ?.  u.run  $(log t.log)
    =?  open  ?=(%learn kind.ev)  (~(put by open) key.ev %.n)
    $(log t.log, out [i.log out])
  =/  live=?
    ?.  =(our.bol owner.key.ev)  %.n
    =/  stk  (~(get by stacks.state) stack.key.ev)
    ?~  stk  %.n
    =/  itm  (~(get by items.u.stk) item.key.ev)
    ?~  itm  %.n
    =(last-review.u.itm `answered-at.ev)
  =.  open  (~(put by open) key.ev &(live !?=(%learn kind.ev)))
  ?.  live  $(log t.log)
  $(log t.log, out [i.log out])
::
::  +live-head: names a replay input, so a batch made from one input is
::  never stored against another: 52 bits of a hash of its ids, which
::  a JavaScript number holds exactly. ~ when there is nothing to replay.
::
++  live-head
  |=  log=(list [id=@ud ev=review-event])
  ^-  (unit @ud)
  ?~  log  ~
  `(end [0 52] (sham (turn log head)))
::
++  review-cards
  |=  selection=?(%all %due)
  ^-  (list review)
  %-  zing
  %+  turn  ~(val by stacks)
  |=  =stack
  =/  selected  ?:(=(%due selection) review-items.stack items.stack)
  %+  turn  ~(val by selected)
  |=  =item  [author.content.item name.stack name.item]
::
::  Round as +unm:chrono:userlib does, folding the half millisecond
::  into the epoch. A second has 2^64 ticks. For 13 decimal digits
::  +scot gives d.ddd.ddd.ddd.ddd, so keep the five groups directly.
::
++  rwkv-ms
  |=  at=@da
  ^-  json
  !.
  =/  ms  (rsh 6 (mul (sub at ^~((sub ~1970.1.1 (div ~s1 2.000)))) 1.000))
  =/  txt  (scot %ud ms)
  ?.  =(17 (met 3 txt))  (numb:enjs:format ms)
  :-  %n
  %+  can  3
  :~  [1 txt]
      [3 (rsh [3 2] txt)]
      [3 (rsh [3 6] txt)]
      [3 (rsh [3 10] txt)]
      [3 (rsh [3 14] txt)]
  ==
::
::  +rwkv-json: what the browser loader needs to run the engine.
::  probabilities cross the boundary as integer parts per million. the
::  loader stops at fresh scores before it reads the revlog, so a fresh
::  read, as the refresh after each accepted batch makes, carries none
::
::    .held is a page that holds the revlog's first .have answers, got
::    with .head. while those ids are still how the revlog starts, the
::    page is sent the list from its last answer on: 'revlog_base' says
::    how many answers come before it, and that last answer comes back
::    so the page can see it is the one it holds. any other page is sent
::    the whole list, from 0. a page that kept up with one answer since
::    reads two rows, where the whole list is every answer ever given
::
++  rwkv-json
  |=  held=(unit [have=@ud head=@ud])
  ^-  json
  =,  enjs:format
  =/  cfg  rwkv.state
  =/  live  live-revlog
  =/  top  (live-head live)
  =/  fresh=?  ?=(^ (live-predictions |.(top)))
  =/  count  (lent live)
  =/  base=@ud
    ?:  fresh  0
    ?~  held  0
    ?:  (gth have.u.held count)  0
    =/  start  ?:(=(count have.u.held) top (live-head (scag have.u.held live)))
    ?.  =(`head.u.held start)  0
    (dec have.u.held)
  %-  pairs
  :~  ['enabled' [%b enabled.cfg]]
      ['target_ppm' (numb (abs:si (need (toi:rd (mul:rd target.cfg (sun:rd 1.000.000))))))]
      ['max_daily' (numb max-daily.cfg)]
      ['min_daily' (numb min-daily.cfg)]
      ['artifact_url' ?~(artifact-url.cfg ~ [%s u.artifact-url.cfg])]
      ['artifact_hash' ?~(artifact-hash.cfg ~ [%s (crip ((x-co:co 64) u.artifact-hash.cfg))])]
      ['head' ?~(top ~ (numb u.top))]
      ['fresh' [%b fresh]]
      ['idempotency_epoch' [%s (scot %da epoch.operating.state)]]
      ['now_ms' (time now.bol)]
      ['revlog_base' (numb base)]
      ['revlog_count' (numb count)]
      :-  'revlog'
      :-  %a
      ?:  fresh  ~
      ::  +live-revlog admits only our own cards.
      ::
      =/  author=json  [%s (scot %p our.bol)]
      %+  turn  (slag base live)
      |=  [id=@ud ev=review-event]
      ^-  json
      !.
      =/  num=json
        ?:  (lth id 1.000)  [%n (scot %ud id)]
        ::  Four digits have the same leading group as the timestamps.
        ?:  (gte id 10.000)  (numb id)
        =/  txt  (scot %ud id)
        [%n (can 3 ~[[1 txt] [3 (rsh [3 2] txt)]])]
      ::  The eight constant keys always form this same map. The
      ::  revlog test compares the noun and its encoding with +pairs.
      ::
      :-  %o
      :+  ['item' [%s item.key.ev]]
        [['owner' author] ~ [['grade' [%s grade.ev]] ~ ~]]
      :+  ['stack' [%s stack.key.ev]]
        :+  ['kind' [%s kind.ev]]
          ~
        :+  ['answered_at' (rwkv-ms answered-at.ev)]
          [['shown_at' (rwkv-ms shown-at.ev)] [['id' num] ~ ~] ~]
        ~
      ~
  ==
::
++  sm2-reviews
  ^-  (list review)
  =/  due  (review-cards %due)
  ::  A timer can insert a card ahead of the one on screen in map
  ::  order. Keep shown cards first until answered, only while due.
  ::
  ?:  =(~ pending-show.state)  due
  =/  groups  (skid due |=(rev=review (~(has by pending-show.state) rev)))
  (weld p.groups q.groups)
::
++  generate-learn
  |=  [=item =recall-grade]
  ^-  learn
  =/  item-status=learn  learn.item
  =/  ease=@rs  (next-ease recall-grade item-status)
  =/  box=@  (next-box recall-grade item-status)
  =/  interval=@dr  (next-interval [ease box item-status])
  (learn [ease interval box])
::
++  next-ease
  |=  [=recall-grade =learn]
  ^-  @rs
  =/  ease-changes=(map ^recall-grade @rs)
  %-  malt
  ^-  (list [^recall-grade @rs])
  :~  [%again .-0.3]
      [%hard .-0.15]
      [%good .0]
      [%easy .0.15]
  ==
  =/  ease-min=@rs  .1.3
  =/  ease-max=@rs  .5.0
  ?:  (lth box.learn 2)
    ease.learn
  =/  chg  (~(got by ease-changes) recall-grade)
  =/  a  (add:rs ease.learn chg)
  ?:  (lth:rs a ease-min)  ease-min
  ?:  (gth:rs a ease-max)  ease-max
  a
::
++  next-box
  |=  [=recall-grade =learn]
  ^-  @
  ?:  ?&
        =(recall-grade %easy)
        =(box.learn 0)
      ==
    2
  ?:  =(recall-grade %again)  0
  (add box.learn 1)
::
++  next-interval
  |=  [next-ease=@rs next-box=@ =learn]
  ^-  @dr
  =/  fixed-intervals=(list @dr)  [~s5 ~m15 ~d1 ~d6 ~]
  ?:  (lth next-box (lent fixed-intervals))
    (snag next-box fixed-intervals)
  (interval-fuzz interval.learn next-ease)
::
++  interval-fuzz
  |=  [interval=@dr next-ease=@rs]
  ^-  @dr
  =/  base  (rs-to-time (mul:rs next-ease (time-to-rs interval)))
  ::  +rad draws an integer. Sample 90% through 110% in millionths.
  =/  ppm  (add 900.000 (~(rad og eny.bol) 200.001))
  (div (mul base ppm) 1.000.000)
::
++  import-from-file
  |=  px=path
  =/  pax=path  (welp /(scot %p our.bol)/[q.byk.bol]/(scot %da now.bol) px)
  =/  name  `@t`+<:(flop pax)
  =/  id  (string-to-symbol (trip name))
  ?:  (~(has by stacks) id)  (fail-action %conflict %stack-id-in-use)
  =/  ark  .^(arch %cy pax)
  ?>  ?=(^ fil.ark)
  =/  text  (clay-file-text pax)
  ?.  ?&((utf8-valid:ev name) (utf8-valid:ev text))
    (fail-action %invalid %invalid-utf8)
  =/  items
    =/  stack-name  `@tas`name
    %+  rust  (trip text)
    %+  more  ;~(pose (just `@`10) (just `@`13))
    ::  Only a blank line may omit the tab. A nonempty fragment
    ::  left unconsumed makes +rust reject the whole file.
    %-  punt
    %+  cook
      |=  [question=tape answer=tape wall]
      ^-  (pair @tas item)
      =/  front  (crip question)
      =/  back  (crip answer)
      =/  uid
        %-  string-to-symbol
        "{<(sham %seer our.bol front back eny.bol)>}"
      :-  uid
      %^  create-item:effects  src.bol  now.bol
      :*  %new-item
          our.bol
          our.bol
          stack-name
          uid
          front
          [read=*rule:clay write=*rule:clay]
          front
          back
      ==
    =/  tab  (just `@`9)
    ;~(plug (star prn) ;~(pfix tab (most tab (star prn))))
  ?~  items  (fail-action %invalid %invalid-import-row)
  =/  filtered  (murn u.items |*(a=(unit *) a))
  =/  rows  (molt filtered)
  ?:  (gte (bounded-item-count:effects rows stack-entity-limit) stack-entity-limit)
    (fail-action %budget-exhausted %affected-limit)
  (poke-seer-action [%new-stack id name rows])
--
