# AliceA demo (Ruby, RSpec, Proxy)

AliceA is an HTTP **client**, the front-end side of the BookOverflow demos. It has no server and no Kafka. It calls two
services:

| Call | Service |
|---|---|
| `GET /BookOverflow/suggestion?email=…` | BookOverflow, for a book recommendation |
| `POST /AliceMessager/config` | AliceMessager, with `{"message":"Hello"}` after a recommendation, or with no body otherwise |

The two services are test doubles. They are Rack apps served by Puma on fixed ports (9101 and 9102) in the test
process, so the Deployagram HTTP Proxy in Docker can reach them as `host.docker.internal`.

## Run the application

AliceA is only the client, so there is nothing to start. `lib/alice_a/app_a.rb` is the whole application.

## Run the tests

Docker must be running. `.env` holds the Deployagram licence key and cloud credentials, and `.deployagram` holds the
licence file. Both are kept out of git, and both are copied from the Java AppA demo, which uses the AppA licence.

```bash
bundle install
bundle exec rspec
```

The suite starts the Collector and the Proxy once. Before each example it posts the Proxy configuration, and at the end
of each example it ends that example's sequence diagram.

## Deployagram

| Item | Value |
|---|---|
| Container (for `markComplete` and flush) | `AliceA` |
| Caller | `AliceA` (not namespaced, as the caller's own tests do not namespace it) |
| BookOverflow callee | `ORG_ctm_01m1j08sx96792d2tysabvyadp:BookOverflow` (namespaced, as AGENTS.md asks for AliceA's tests) |
| AliceMessager callee | `AliceMessager` (not namespaced, as AGENTS.md does not ask for it) |
| Build ID | `gha-ruby-alicea-rspec-proxy-<run number>` |

The routing matches the Node AppA demo (`nodejs/deployagram-nodejs-appA-mocha-proxy-demo/test/environment.ts`).

## Pipeline

`.github/workflows/prod-release.yml` runs the tests, marks the test run complete, runs the contract query, flushes to
Deployagram Cloud, runs the contract check, and then pretends to deploy to Prod. It needs the five repository secrets:
`DEPLOYAGRAM_CLIENT_ID`, `DEPLOYAGRAM_CLOUD_USERNAME`, `DEPLOYAGRAM_CLOUD_PASSWORD`, `DEPLOYAGRAM_LICENSE_KEY` and
`DEPLOYAGRAM_LICENSE`.

## Status

- [x] Application: `lib/alice_a/app_a.rb`
- [x] Service tests: `spec/recommend_book_spec.rb` and `spec/load_config_spec.rb`, through the Proxy
- [ ] Pipeline run on GitHub, and the five secrets set

## License Files

You will need to obtain a license to be able to use Deployagram. This can be done through the deployagram.com site.
