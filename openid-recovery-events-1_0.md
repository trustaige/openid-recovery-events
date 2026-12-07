---
title: OpenID Recovery Events 1.0 - draft 01
abbrev: Recovery-Events
docname: openid-recovery-events-1_0
date: 2026-12-08

ipr: none
cat: std
wg: Shared Signals

coding: us-ascii
pi:
  toc: yes
  sortrefs: yes
  symrefs: yes
  private: yes

author:
      -
        ins: U. Enudeme
        name: Uzondu Enudeme
        org: Trustaige Limited
        email: uzondu@trustaige.com

normative:
  RFC2119:
  RFC8174:
  RFC8417: # Security Event Token (SET)
  RFC9493: # Subject Identifier Formats for SETs
  SSF:
    target: https://openid.net/specs/openid-sharedsignals-framework-1_0-final.html
    title: OpenID Shared Signals Framework Specification 1.0
    author:
      -
        ins: A. Tulshibagwale
      -
        ins: T. Cappalli
      -
        ins: M. Scurtescu
      -
        ins: A. Backman
      -
        ins: J. Bradley
      -
        ins: S. Miel
  RISC:
    target: https://openid.net/specs/openid-risc-1_0-final.html
    title: OpenID RISC Profile Specification 1.0
    author:
      -
        ins: M. Scurtescu
      -
        ins: A. Backman
      -
        ins: P. Hunt
      -
        ins: J. Bradley
      -
        ins: S. Bounev
      -
        ins: A. Tulshibagwale
  CAEP:
    target: https://openid.net/specs/openid-caep-1_0-final.html
    title: OpenID Continuous Access Evaluation Profile 1.0
    author:
      -
        ins: T. Cappalli
      -
        ins: A. Tulshibagwale

informative:
  OIDC:
    target: https://openid.net/specs/openid-connect-core-1_0.html
    title: OpenID Connect Core 1.0 incorporating errata set 2
    author:
      -
        ins: N. Sakimura
      -
        ins: J. Bradley
      -
        ins: M. Jones
      -
        ins: B. de Medeiros
      -
        ins: C. Mortimore
  DADE:
    target: https://github.com/derrumbe/openid-dade-events
    title: OpenID Death and the Digital Estate Event Profile, draft 00
    author:
      -
        org: OpenID DADE community group
  SSWG-ISSUE-21:
    target: https://github.com/openid/sharedsignals/issues/21
    title: Define process for creating new events
    author:
      -
        org: OpenID Shared Signals Working Group

--- abstract

This specification defines Security Event Token (SET) {{RFC8417}} event types
that tell a Receiver how an account recovery progressed and ended: whether
access was granted, and whether the recovery was cancelled, completed, reversed
or contested. It adds an optional recovery identifier to
the Recovery Activated event of the RISC profile {{RISC}}, so that a Receiver
can relate every event about one recovery attempt. The events describe
outcomes that every account recovery has, whatever mechanism a Transmitter
uses to verify the account holder, and disclose no such mechanism.

--- middle

# Introduction {#introduction}

Phishing-resistant authentication moves account takeover towards account
recovery: an attacker impersonates the account holder to a support desk,
persuades a trusted contact, or defeats a remote identity check. When such a
recovery succeeds, the account has been taken over, yet to a Receiver it looks
the same as an account in steady use.

The RISC profile {{RISC}} defines Recovery Activated, which signals that an
account activated a recovery flow. It carries no attributes, and no event says
how the recovery ended. CAEP {{CAEP}} Credential Change reports the credential
a recovery binds, but not that a recovery bound it. A Receiver therefore
cannot tell a recovered account from one in routine use, cannot learn that a
recovery was undone, and cannot relate one recovery's events to each other.

This specification defines five event types (Recovery Cancelled, Recovery
Granted, Recovery Completed, Recovery Reversed and Recovery Contested) and
optional claims on Recovery Activated. It is additive: it changes no existing
event, and a Receiver that does not implement it is unaffected.

Deployed recovery flows differ in ways that matter to a Receiver: some learn
which account is being recovered only partway through, some end by issuing a
time-limited grant through which a new credential is bound later, and they
revoke the Prior Credentials at different moments, or not at all. The events
here are defined so that each of these flows maps onto them;
{{deployed-flows}} shows how common recovery patterns do.

The specification describes outcomes, not mechanisms. It does not prescribe
how a Transmitter verifies an account holder, and no claim reveals it.
Receiver policy is out of scope, apart from the guidance in
{{receiver-behavior}}.

## Notational Conventions

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL
NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "NOT RECOMMENDED",
"MAY", and "OPTIONAL" in this document are to be interpreted as
described in BCP 14 {{RFC2119}} {{RFC8174}} when, and only when,
they appear in all capitals, as shown here.

## Terminology {#terminology}

This specification uses the terms "Transmitter", "Receiver", "Subject" and
"Event Stream" defined in {{SSF}}, and defines the following:

Recovery
: A process by which an account holder who cannot use any credential bound to
an account regains access to it, ending with a new credential bound to the
account.

Recovery Attempt
: One instance of a Recovery, from its Activation until it is cancelled or
completed. A completed Recovery Attempt may later be reversed.

Activation
: The point at which the Transmitter first associates a Recovery Attempt with
an account. A flow that begins before the account is known, for example by
looking up accounts from a phone number or an email address, is activated
only once it is associated with one. A flow associated with several accounts
is a separate Recovery Attempt for each. Enrolling a recovery method, such as
designating a recovery contact, is not an Activation.

Recovery Grant
: A time-limited means, issued when a Recovery Attempt succeeds, through which
a new credential can be bound to the account, such as a reset link, a
temporary access code or a one-time enrolment. A Recovery that binds the new
credential directly issues none.

Prior Credential
: A credential bound to the account before the Recovery Attempt was activated.

Recovered Credential
: The credential a completed Recovery Attempt bound to the account.

Reversal
: The undoing of a completed Recovery Attempt, in which the Transmitter
revokes the Recovered Credential because the Recovery was disputed.

Contest
: A state in which the Transmitter restricts the account because a competing
claim to it exists.

## Relationship to Other Specifications {#relationship}

The event types defined here belong to the RISC family {{RISC}} and are
delivered as SETs {{RFC8417}} over Event Streams as defined in {{SSF}}. The
optional claims of CAEP {{CAEP}} Section 2 (`event_timestamp`,
`initiating_entity`, `reason_admin` and `reason_user`) apply to every event in
this specification unchanged. Credential types use the values of the CAEP
Credential Change event.

RISC already signals account takeover with Account Disabled and its `reason`
`hijacking` ({{RISC}} Section 2.3). Recovery Reversed is a different statement:
a takeover through recovery was undone, and the account is back with its
rightful holder. The account stays enabled, so a Receiver revokes what was
issued while the Recovery stood and reviews that interval, rather than
disabling the account. A Transmitter whose policy also disables the account
sends both events; neither replaces the other.

The placement of these event types, under the RISC namespace or another, is
for the Shared Signals Working Group to decide ({{open-issues}}).

# Recovery Identifier {#recovery-id}

recovery_id

> JSON string: identifies one Recovery Attempt to one Receiver. It is REQUIRED
on every event type defined in this specification, and RECOMMENDED on Recovery
Activated ({{recovery-activated}}).

A Transmitter:

1. MUST use the same `recovery_id` in every event about one Recovery Attempt
   that it sends to one Receiver;
2. MUST use a different `recovery_id` for each Receiver to which it sends
   events about the same Recovery Attempt;
3. MUST generate `recovery_id` so that it cannot be derived from any
   identifier of the Subject, nor from the value sent to another Receiver;
4. MUST NOT reuse a `recovery_id` for another Recovery Attempt.

A keyed hash of an internal identifier of the Recovery Attempt and an
identifier of the Receiver, truncated to at least 128 bits, satisfies these
requirements. Requirement 2 exists because one account's Recovery is often
announced to several Receivers, such as every relying party the account signs
in to; it is the reason OpenID Connect offers pairwise subject identifiers
({{OIDC}} Section 8). See {{privacy-considerations}}.

# Event Types {#event-types}

The base URI for the event types defined here is
`https://schemas.openid.net/secevent/risc/event-type/`.

The Subject of each event is the Subject as the Receiver knows it, using a
format defined in {{RFC9493}} or {{SSF}}.

## Recovery Activated (additional claim) {#recovery-activated}

Event Type URI:

`https://schemas.openid.net/secevent/risc/event-type/recovery-activated`

This specification adds the following claims to the Recovery Activated event
defined in {{RISC}}. A Receiver that does not implement this specification
ignores them, as {{SSF}} requires for unrecognized claims. A Transmitter sends
Recovery Activated at the Activation of a Recovery Attempt, and not before.

recovery_id

> RECOMMENDED, JSON string: as defined in {{recovery-id}}.

cancellable_until

> OPTIONAL, JSON number: the end of a period during which the Recovery Attempt
can still be cancelled before it succeeds, for example a waiting period or a
security delay, as a NumericDate. A Transmitter whose Recovery has no such
period omits it.

When `event_timestamp` is included, its value MUST represent the time at which
the Recovery Attempt was activated.

~~~json
{
    "iss": "https://idp.example.com/",
    "jti": "4f1c7e0a9b2f4c51",
    "iat": 1796342460,
    "aud": "https://rp-a.example.com/",
    "sub_id": {
        "format": "iss_sub",
        "iss": "https://idp.example.com/",
        "sub": "a-81f3c2"
    },
    "events": {
        "https://schemas.openid.net/secevent/risc/event-type/recovery-activated": {
            "recovery_id": "c39e1b7d5a04f2e8b61d9c07a3f5e214",
            "event_timestamp": 1796342400
        }
    }
}
~~~
{: #recovery-activated-example-a title="Example: Recovery Activated, as
 Receiver A receives it"}

~~~json
{
    "iss": "https://idp.example.com/",
    "jti": "9a2d41e6c0b37f15",
    "iat": 1796342460,
    "aud": "https://rp-b.example.com/",
    "sub_id": {
        "format": "iss_sub",
        "iss": "https://idp.example.com/",
        "sub": "b-07d9e4"
    },
    "events": {
        "https://schemas.openid.net/secevent/risc/event-type/recovery-activated": {
            "recovery_id": "5b8f0e2c71d64a93e0c5b18f2d7a6c41",
            "event_timestamp": 1796342400
        }
    }
}
~~~
{: #recovery-activated-example-b title="Example: the same Recovery Attempt,
 as Receiver B receives it, with its own Subject and recovery_id"}

## Recovery Cancelled {#recovery-cancelled}

Event Type URI:

`https://schemas.openid.net/secevent/risc/event-type/recovery-cancelled`

Recovery Cancelled signals that a Recovery Attempt ended without completing.
No credential was bound to the account by it.

### Event-Specific Claims {#recovery-cancelled-claims}

recovery_id

> REQUIRED, JSON string: as defined in {{recovery-id}}.

cancelled_by

> REQUIRED, JSON string: what ended the Recovery Attempt. This MUST be one of
the following strings, or any other value supported mutually by the
Transmitter and the Receiver:
>
> * `prior-credential`: a Prior Credential was used to cancel it
> * `account-holder`: the account holder cancelled it through another channel
> * `recovery-contact`: one or more people designated in advance as recovery
>   contacts cancelled it
> * `expired`: it was not completed within the period the Transmitter allows,
>   including a Recovery Grant that expired unused
> * `admin`: an administrator of the Transmitter cancelled it
> * `transmitter`: the Transmitter abandoned it, for example because it could
>   not be started

A Recovery Attempt whose Recovery Grant is revoked or expires before any
credential is bound through it is cancelled, not completed.

When `event_timestamp` is included, its value MUST represent the time at which
the Recovery Attempt ended.

### Examples {#recovery-cancelled-examples}

~~~json
{
    "iss": "https://idp.example.com/",
    "jti": "5e0f9d3ab7c2814e",
    "iat": 1796688060,
    "aud": "https://rp-a.example.com/",
    "sub_id": {
        "format": "iss_sub",
        "iss": "https://idp.example.com/",
        "sub": "a-81f3c2"
    },
    "events": {
        "https://schemas.openid.net/secevent/risc/event-type/recovery-cancelled": {
            "recovery_id": "e7a20c94f16b3d58a9c4e01b7f2d6385",
            "cancelled_by": "expired",
            "initiating_entity": "policy",
            "event_timestamp": 1796688000
        }
    }
}
~~~
{: #recovery-cancelled-example title="Example: a Recovery Attempt that
 lapsed"}

## Recovery Granted {#recovery-granted}

Event Type URI:

`https://schemas.openid.net/secevent/risc/event-type/recovery-granted`

Recovery Granted signals that a Recovery Attempt succeeded and the Transmitter
issued a Recovery Grant, through which a new credential can be bound to the
account. No credential has been bound through it yet. Whoever holds the grant
can now take over the account, so a Receiver can act at this point rather than
at Recovery Completed. A Transmitter whose Recovery binds the Recovered
Credential directly does not send it.

The Recovery Attempt then ends with Recovery Completed, when a credential is
bound through the grant, or with Recovery Cancelled, when the grant expires or
is revoked unused.

### Event-Specific Claims {#recovery-granted-claims}

recovery_id

> REQUIRED, JSON string: as defined in {{recovery-id}}.

prior_credentials

> REQUIRED, JSON string: the state of the Prior Credentials once the grant is
issued, with the values and meaning defined for Recovery Completed
({{recovery-completed-claims}}).

prior_credentials_until

> OPTIONAL, JSON number: as defined for Recovery Completed.

grant_expires_at

> OPTIONAL, JSON number: the time at which the Recovery Grant stops being
usable, as a NumericDate.

When `event_timestamp` is included, its value MUST represent the time at which
the Recovery Grant was issued.

### Examples {#recovery-granted-examples}

~~~json
{
    "iss": "https://idp.example.com/",
    "jti": "b81c4e7f20a9d356",
    "iat": 1796601060,
    "aud": "https://rp-a.example.com/",
    "sub_id": {
        "format": "iss_sub",
        "iss": "https://idp.example.com/",
        "sub": "a-81f3c2"
    },
    "events": {
        "https://schemas.openid.net/secevent/risc/event-type/recovery-granted": {
            "recovery_id": "c39e1b7d5a04f2e8b61d9c07a3f5e214",
            "prior_credentials": "revoked",
            "grant_expires_at": 1796604600,
            "initiating_entity": "admin",
            "event_timestamp": 1796601000
        }
    }
}
~~~
{: #recovery-granted-example title="Example: an administrator reset that
revoked the Prior Credentials and issued a one-hour enrolment link"}

## Recovery Completed {#recovery-completed}

Event Type URI:

`https://schemas.openid.net/secevent/risc/event-type/recovery-completed`

Recovery Completed signals that a Recovery Attempt succeeded and a new
credential is bound to the account. When the Recovery issued a Recovery Grant,
it is sent once a credential is bound through that grant.

### Event-Specific Claims {#recovery-completed-claims}

recovery_id

> REQUIRED, JSON string: as defined in {{recovery-id}}.

prior_credentials

> REQUIRED, JSON string: the state of the Prior Credentials. This MUST be one
of the following strings:
>
> * `retained`: Prior Credentials still work, and so can be used to reverse
>   the Recovery
> * `revoked`: Prior Credentials were revoked by the Recovery

prior_credentials_until

> OPTIONAL, JSON number: when `prior_credentials` is `retained`, the time at
which the Transmitter has scheduled their revocation, as a NumericDate. It is
omitted when no revocation is scheduled.

credential_type

> OPTIONAL, JSON string: the type of the Recovered Credential, using the values
of the `credential_type` claim of the CAEP Credential Change event {{CAEP}}.

limited_trust_until

> OPTIONAL, JSON number: the end of a period during which the Transmitter
considers the account recently recovered, as a NumericDate. A Transmitter that
imposes no such period omits it. A Receiver MAY apply its own period whether
or not this claim is present.

recovery_method

> OPTIONAL, JSON string: a coarse family of the verification relied on. A
Transmitter MAY omit this claim. When present, it MUST be one of the following
strings, or a value supported mutually by the Transmitter and the Receiver:
>
> * `recovery-contact`: one or more people designated in advance approved it
> * `identity-proofing`: document or biometric identity verification
> * `admin-assisted`: an administrator or support agent of the Transmitter
>   restored access
> * `email-link`
> * `phone`
> * `recovery-code`

When `event_timestamp` is included, its value MUST represent the time at which
the Recovered Credential was bound.

### Examples {#recovery-completed-examples}

~~~json
{
    "iss": "https://idp.example.com/",
    "jti": "8a44f0c2d6e1b937",
    "iat": 1796601660,
    "aud": "https://rp-a.example.com/",
    "sub_id": {
        "format": "iss_sub",
        "iss": "https://idp.example.com/",
        "sub": "a-81f3c2"
    },
    "events": {
        "https://schemas.openid.net/secevent/risc/event-type/recovery-completed": {
            "recovery_id": "c39e1b7d5a04f2e8b61d9c07a3f5e214",
            "prior_credentials": "retained",
            "credential_type": "fido2-platform",
            "initiating_entity": "user",
            "event_timestamp": 1796601600
        }
    }
}
~~~
{: #recovery-completed-example title="Example: a completed Recovery that
 Prior Credentials can still reverse"}

## Recovery Reversed {#recovery-reversed}

Event Type URI:

`https://schemas.openid.net/secevent/risc/event-type/recovery-reversed`

Recovery Reversed signals that a completed Recovery Attempt was undone, and
that the Transmitter revoked the Recovered Credential because the Recovery was
disputed.

Many deployed flows settle disputes before completion instead, by letting the
account holder cancel during a waiting period ({{recovery-cancelled}}). A
Reversal arises where the Prior Credentials outlive completion, for example
when their revocation is scheduled for a later time or left to the account
holder ({{deployed-flows}}).

### Event-Specific Claims {#recovery-reversed-claims}

recovery_id

> REQUIRED, JSON string: as defined in {{recovery-id}}.

reversed_by

> REQUIRED, JSON string: what undid the Recovery. This MUST be one of the
following strings, or any other value supported mutually by the Transmitter
and the Receiver:
>
> * `prior-credential`: a Prior Credential was used to dispute it
> * `account-holder`: the account holder disputed it through another channel
> * `admin`: an administrator of the Transmitter undid it
> * `policy`: a policy of the Transmitter undid it

When `event_timestamp` is included, its value MUST represent the time at which
the Recovered Credential was revoked.

### Examples {#recovery-reversed-examples}

~~~json
{
    "iss": "https://idp.example.com/",
    "jti": "c2b9e7a15f30d468",
    "iat": 1796612460,
    "aud": "https://rp-a.example.com/",
    "sub_id": {
        "format": "iss_sub",
        "iss": "https://idp.example.com/",
        "sub": "a-81f3c2"
    },
    "events": {
        "https://schemas.openid.net/secevent/risc/event-type/recovery-reversed": {
            "recovery_id": "c39e1b7d5a04f2e8b61d9c07a3f5e214",
            "reversed_by": "prior-credential",
            "initiating_entity": "user",
            "reason_user": {
                "en": "A recovery you did not request was undone."
            },
            "event_timestamp": 1796612400
        }
    }
}
~~~
{: #recovery-reversed-example title="Example: a Recovery disputed with a
 Prior Credential"}

## Recovery Contested {#recovery-contested}

Event Type URI:

`https://schemas.openid.net/secevent/risc/event-type/recovery-contested`

Recovery Contested signals that a competing claim to the account exists, and
that the Transmitter restricts the account until one claim is settled. A
Transmitter that never restricts an account for this reason never sends it.

### Event-Specific Claims {#recovery-contested-claims}

recovery_id

> REQUIRED, JSON string: as defined in {{recovery-id}}, naming the Recovery
Attempt whose progress is restricted.

contest_reason

> REQUIRED, JSON string: why the account is restricted. This MUST be one of
the following strings, or any other value supported mutually by the
Transmitter and the Receiver:
>
> * `concurrent-recovery`: another Recovery Attempt was activated
> * `prior-credential-active`: a Prior Credential was used during the attempt
> * `objection`: the account holder objected through another channel
> * `admin`: an administrator of the Transmitter restricted it

### Examples {#recovery-contested-examples}

~~~json
{
    "iss": "https://idp.example.com/",
    "jti": "7d3e0b9f2a1c5846",
    "iat": 1796350860,
    "aud": "https://rp-a.example.com/",
    "sub_id": {
        "format": "iss_sub",
        "iss": "https://idp.example.com/",
        "sub": "a-81f3c2"
    },
    "events": {
        "https://schemas.openid.net/secevent/risc/event-type/recovery-contested": {
            "recovery_id": "c39e1b7d5a04f2e8b61d9c07a3f5e214",
            "contest_reason": "concurrent-recovery",
            "initiating_entity": "policy",
            "event_timestamp": 1796350800
        }
    }
}
~~~
{: #recovery-contested-example title="Example: a second Recovery Attempt
 activated during the first"}

# Transmitter Requirements {#transmitter-requirements}

A Transmitter that supports this specification:

1. MUST, for every Recovery Attempt it announced with Recovery Activated to a
   Receiver, later send that Receiver Recovery Cancelled or Recovery Completed
   with the same `recovery_id`;
2. MUST send Recovery Cancelled with `cancelled_by` `expired` when a Recovery
   Attempt lapses, rather than letting it end without an event;
3. MUST send Recovery Reversed only when it revokes a Recovered Credential
   because the Recovery was disputed, and MUST NOT send it for an ordinary
   credential removal;
4. SHOULD, on Reversal, also revoke credentials that were bound after the
   Recovery by means of the Recovered Credential, or of a credential so bound;
5. SHOULD send CAEP Session Revoked {{CAEP}} for each session established with
   a credential revoked under requirement 4 or by the Reversal itself;
6. SHOULD send CAEP Credential Change {{CAEP}} for each credential a Recovery
   binds or a Reversal revokes, so that Receivers implementing only CAEP remain
   correct;
7. MUST send Recovery Contested before restricting an account because of a
   competing claim, and MUST later settle the Contest with Recovery Completed,
   Recovery Cancelled or Recovery Reversed under the same `recovery_id`;
8. MUST NOT include in any event the identity of recovery contacts, vouchers,
   support staff, documents, or any other party or artifact relied on to verify
   the account holder;
9. MUST inform the account holder of every Recovery Attempt through every
   channel the Transmitter holds for them;
10. MUST NOT send Recovery Activated, or any other event about a Recovery
    Attempt, before its Activation;
11. MUST, when a Recovery ends by issuing a Recovery Grant, send Recovery
    Granted before the grant can be used, and later end the Recovery Attempt
    with Recovery Completed or Recovery Cancelled under the same
    `recovery_id`.

# Receiver Behavior {#receiver-behavior}

A Receiver:

1. MUST process the events of one `recovery_id` by `event_timestamp`, and MUST
   accept an outcome event that arrives before its Recovery Activated;
2. SHOULD act on each event type at most once per `recovery_id`, because
   delivery can repeat;
3. MUST ignore any event for a Recovery Attempt it has already seen reversed;
4. MUST NOT treat any event defined here as authentication of the account
   holder.

The following responses are guidance only. What a Receiver does with an event
is its own policy.

| Event | Suggested response |
| --- | --- |
| Recovery Activated | Record the attempt by `recovery_id`; no restriction is needed yet. With `cancellable_until`, expect no outcome before that time |
| Recovery Granted | Treat the account as passing to whoever holds the grant: hold or step up privileged actions from now, rather than from Recovery Completed |
| Recovery Cancelled | Close the record; nothing changed on the account |
| Recovery Completed | Allow ordinary use; hold or step up privileged actions until the account holder re-confirms or the Receiver's own period ends |
| Recovery Completed, `prior_credentials` `retained` | Expect that the Recovery may be reversed; avoid irreversible actions meanwhile |
| Recovery Reversed | Revoke sessions and tokens issued since the matching Recovery Completed; release any hold; review changes made in that interval |
| Recovery Contested | Restrict the account to low-risk actions until an event with the same `recovery_id` settles it |
{: #receiver-guidance title="Suggested Receiver responses"}

A Receiver that revokes everything issued since Recovery Completed can sign out
the account holder if they signed in again with a Prior Credential after the
Recovery. Session Revoked events sent under requirement 5 of
{{transmitter-requirements}} let a Receiver revoke only the affected sessions.

# Security Considerations {#security-considerations}

Any implementation of the events described in this document SHOULD comply with
the Shared Signals Framework {{SSF}}, including validation of the SET's
signature, issuer, audience and `jti`.

Signals, not proof
: The events report the Transmitter's view of a Recovery. A Receiver MUST NOT
treat them as authentication of the account holder.

No mechanism disclosed
: A claim describing how the account holder was verified tells every Receiver
how to attack the Transmitter's recovery, and invites Receivers to treat the
claim as proof. This specification therefore defines no such claim beyond the
coarse and optional `recovery_method`.

Contests as denial of service
: An attacker could activate competing Recovery Attempts to hold an account in
the Contest state. A Transmitter SHOULD rate-limit Recovery Attempts and
Contests per account, and SHOULD authenticate an objection.

Reversal completeness
: A Recovered Credential can be used to bind further credentials before a
Reversal. Unless they are revoked too (requirement 4 of
{{transmitter-requirements}}), the Reversal leaves the account reachable.

Grants as bearer access
: A Recovery Grant can be used by whoever holds it. The account is at risk from
the moment it is issued, not from the moment a credential is bound, which is
why Recovery Granted exists and why `grant_expires_at` bounds the exposure.

Lookups before Activation
: A flow that finds accounts from a phone number or an email address must not
announce a Recovery to the accounts it merely looked up. Requirement 10 of
{{transmitter-requirements}} keeps such lookups out of every Event Stream.

# Privacy Considerations {#privacy-considerations}

Correlation across Receivers
: One account's Recovery is often announced to several Receivers, such as
every relying party the account signs in to. A `recovery_id` shared between
them would let two Receivers learn that two of
their users are one person. {{recovery-id}} therefore requires a different
value for each Receiver.

Correlation by time
: An identical `event_timestamp` arriving at several Receivers is a weaker
correlator of the same kind. CAEP Credential Change already carries it. So do
`cancellable_until`, `grant_expires_at` and `prior_credentials_until`, which
derive from the same moments. This specification does not require coarsening
them ({{open-issues}}).

Data minimization
: Events carry no recovery contacts, vouchers, staff or documents (requirement
8 of {{transmitter-requirements}}).

Disclosure
: A Transmitter informs the account holder of every Recovery Attempt. A
Receiver SHOULD NOT reveal Recovery details to a session established after the
Recovery.

--- back

# Recovery Patterns {#deployed-flows}

This appendix is informative. It describes recovery patterns in common use and
maps each onto the events of this specification, to show that the events fit
recovery flows generally rather than one design.

Lookup before the account is known
: A flow begins from a phone number, a recovery email address or a name, and
lists the accounts that match once the person passes a check. Activation is
when an account is chosen; the lookup alone is not announced (requirement 10
of {{transmitter-requirements}}). A flow that continues for several accounts is
a separate Recovery Attempt for each.

Waiting period the account holder can cancel
: Recovery proceeds only after a delay of hours to weeks, during which a device
still signed in, the account's password or another Prior Credential cancels it.
Recovery Activated with `cancellable_until`; Recovery Cancelled with
`prior-credential` or `account-holder`.

Temporary access credential
: Once verified, the account holder receives a time-limited pass, valid for
minutes to days, through which new credentials are registered; earlier
credentials remain. Recovery Granted with `grant_expires_at` and
`prior_credentials` `retained`; Recovery Completed when a new credential is
registered; Recovery Cancelled with `expired` if the pass is never used.

Administrator reset with an expiring link
: An administrator resets the account's credentials at once, and the account
holder sets new ones through an emailed link that expires, or with a temporary
password the administrator sets. Recovery Granted with `prior_credentials`
`revoked`, `grant_expires_at` and `initiating_entity` `admin`; Recovery
Completed when a new credential is set; Recovery Cancelled with `expired`
otherwise.

Direct reset
: The new credential is set in the step that verifies the account holder, and
other sessions end, sometimes with exceptions. Recovery Completed, without
Recovery Granted.

Recovery contacts
: People the account holder designated in advance help them back in: a
contact's device releases an authorization after security checks, or a
threshold of contacts confirms the account holder. Recovery Granted when the
authorization is presented or the threshold is met, then Recovery Completed;
`recovery_method` `recovery-contact` if the Transmitter discloses it.

Guardians with a cancellation delay
: Guardians, or a recoverer designated in advance, start the recovery of an
account; its owner, with the agreement of guardians or signers where the
account requires it, can cancel it during a delay of days to weeks; executing
it replaces the owner's keys. Recovery Activated with `cancellable_until`;
Recovery Cancelled with `prior-credential` or `recovery-contact`; Recovery
Completed with `prior_credentials` `revoked`.

Scheduled revocation of Prior Credentials
: Methods removed in the course of a recovery stay usable for a period, such as
thirty days, and their removal can be undone meanwhile. Recovery Completed with
`prior_credentials` `retained` and `prior_credentials_until` at the end of the
period; a dispute within it is what Recovery Reversed describes.

Across these patterns the account is not always known when recovery begins,
the party that starts it is often not the account holder, recovery often ends
with a grant rather than a bound credential, and Prior Credentials are revoked
at the grant, at binding, after a delay or not at all. The definitions of
Activation and Recovery Grant, Recovery Granted, and `prior_credentials_until`
exist for these differences.

# Implementation Status {#implementation-status}

This section records known implementations at the time of writing, as the
working group may wish to weigh running code. It is to be removed before
publication as a final specification.

Trustaige identity platform (Trustaige Limited)

: Recovery mechanisms: recovery by email or recovery code, and recovery by
recovery contacts, a threshold of whom confirm the account holder in person
beside a new device. Both end by issuing a one-time passkey enrolment link,
and both send the same events.

: Transmitter: sends Recovery Activated with `recovery_id`, and Recovery
Cancelled, Recovery Granted, Recovery Completed and Recovery Reversed, under interim Trustaige
event type URIs
(`https://schemas.trustaige.com/secevent/recovery/event-type/`), to every
Receiver with an Event Stream for the account. `recovery_id` is derived per
Recovery Attempt and per Receiver, and an automated test fails if two
Receivers' events about one Recovery share any value other than the
timestamp. Lapsed attempts are announced by a periodic sweep. A Reversal
also revokes every credential bound since by means of the Recovered
Credential. Recovery Contested is not sent.

: Receiver: the same platform acts on these events from the token alone. It
keeps one record per `recovery_id`; on Recovery Completed it
holds the account holder's administrator roles until they re-confirm them or
another administrator restores them; on Recovery Reversed it ends sessions and
revokes refresh tokens issued since the Recovery completed.

: Lessons: `recovery_id` was sufficient to relate every stage, including
outcomes delivered before their activation; a cancellation outcome was needed
to tell an ended attempt from a running one; a Receiver bounds what to revoke
by the completion time, which a Receiver whose stream began later lacks;
revoking everything since completion can sign out the rightful account holder;
the first implementation left credentials bound by the Recovered Credential in
place after a Reversal (now requirement 4); and the Receiver chose its own
reduced-trust policy without `limited_trust_until`. Recovery by recovery
contacts begins before the account is known, since the new device does not
say whose it is until the first contact confirms the account holder, which led
to the definition of Activation. Both mechanisms first sent Recovery Completed
when the enrolment link was issued, before any credential was bound, which led
to Recovery Granted.

# Open Issues {#open-issues}

1. Placement: the RISC namespace, as here, CAEP, or a new profile namespace as
   {{DADE}} uses?
2. Should Recovery Reversed carry the completion time of the Recovery, so a
   Receiver whose stream began after Recovery Completed can bound what to
   revoke? It adds a timestamp shared across Receivers.
3. Should requirement 5 of {{transmitter-requirements}} be a MUST?
4. Should `recovery_method` remain, move to a registry, or be removed?
5. Should `limited_trust_until` remain, or reduced trust be left to Receiver
   policy and CAEP Assurance Level Change?
6. Should a minimum subset (Recovery Cancelled, Completed and Reversed, each
   with `recovery_id`) join the CAEP Interoperability Profile?
7. The working group has no written process for new event types
   {{SSWG-ISSUE-21}}. Is an individual draft the preferred route?
8. Should the specification give guidance on coarsening `event_timestamp`,
   and the other times derived from it, across Receivers?
9. CAEP's `initiating_entity` has no value for a recovery contact or guardian,
   who starts or approves the Recovery in several deployed flows. Should this
   specification define one, or leave it to `recovery_method`?
10. Should a Recovery Grant be announced by its own event type, as here, or by a
    claim on Recovery Completed?

# Acknowledgements

The author thanks the members of the OpenID Foundation Shared Signals Working
Group, whose RISC and CAEP profiles this specification builds on.

# Notices

Copyright (c) 2026 Trustaige Limited.

This document is an individual draft, offered as input to the OpenID
Foundation Shared Signals Working Group. It is not a publication of the OpenID
Foundation, and it has not been adopted or endorsed by the Foundation or the
working group.

Trustaige Limited grants any interested party a non-exclusive, royalty-free,
worldwide licence to reproduce, prepare derivative works from, distribute and
display this document, solely for the purposes of developing specifications
and implementing this draft, provided that attribution is made to Trustaige
Limited as its source.

Contributions to this draft are made under the OpenID Foundation Contribution
Agreement. If the working group adopts this draft, the OpenID Foundation's
notices replace this section.

# Document History

-01

* Defined Activation: an attempt is announced only once it is associated with
  an account, and enrolling a recovery method is not an attempt.
* Added Recovery Granted and the Recovery Grant, for flows that end by issuing
  a time-limited means to bind a new credential rather than binding one.
* Added `cancellable_until` on Recovery Activated, `prior_credentials_until` on
  Recovery Granted and Recovery Completed, and `grant_expires_at`.
* Added the `cancelled_by` value `recovery-contact`.
* Added transmitter requirements 10 and 11, receiver guidance for Recovery
  Granted, and security and privacy considerations for grants and lookups.
* Added an appendix mapping common recovery patterns onto the events, and open
  issues 9 and 10.

-00

* Initial individual draft, with implementation experience from a Transmitter
  and a Receiver.
