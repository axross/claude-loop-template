# Input Validation

Parse untrusted input at the boundary. In review, verify that only the parsed value reaches a query, fetch, redirect or rendered page.

## Build Securely

The boundary contract defines the accepted shape and the response to missing or malformed input.

**Guidelines:**

- MUST parse every request input (route params, query params, JSON body, form data, headers) through a schema or validation library at the boundary, then use only the parsed result downstream.
- MUST check the runtime shape before coercion. For a scalar query parameter, handle missing and repeated values according to the [failure contract](#failed-parses) before passing a string downstream.
- MUST route an identifier or filter into the data layer's typed/parameterized query interface — never a string-concatenated or template-built query.
- MUST parse a data-layer record through its schema before returning it, so shape drift and non-public fields never reach a consumer.
- MUST validate a parseable input (e.g., `URL.canParse(href)`) before constructing a render node or forwarding it to a `fetch`.
- MUST restrict an upload to an allowlisted content type and rewrite its filename to a generated safe name (e.g., `${uuid}.${ext}`).

## Route Inputs (params, query params)

Callers choose the route and query values in a request. A static type assertion leaves the runtime value untouched.

**Guidelines:**

- MUST flag a Critical when a route or query parameter reaches a data-layer query, a `fetch` URL, or a redirect target without a schema parse or equivalent runtime check for the expected shape.
- MUST flag a Major when a boolean query param is coerced via a truthy check (`if (query.flag)`) instead of value comparison (`query.flag === "true"`). The project's established pattern uses explicit value comparison — diverging risks treating a `?flag=false` value as truthy.
- MUST flag a Critical when a dynamic segment (e.g., an identifier path param) is passed into an equality filter without ensuring it is a string. An array value can bypass an equals filter.

**Example:** This request handler requires exactly one `q` string. It reads every occurrence from the request URL and returns HTTP 400 if the tuple fails validation.

```jsx
import { renderToStaticMarkup } from "react-dom/server";
import { z } from "zod";

const SearchTermOccurrences = z.tuple([z.string()]);

function handleSearch(request) {
  const { searchParams } = new URL(request.url);
  const result = SearchTermOccurrences.safeParse(searchParams.getAll("q"));
  if (!result.success) {
    return new Response("Expected one search term.", { status: 400 });
  }
  const [term] = result.data;
  return new Response(renderToStaticMarkup(<p>{term}</p>), {
    headers: { "Content-Type": "text/html; charset=utf-8" },
  });
}
```

`?q=A%26B%20%3C%20C` supplies one string, `A&B < C`. The JSX child displays those characters as literal text. A missing or repeated `q` returns the fixed message before any input reaches the [HTML text sink](./injection-and-output-encoding.md#text-and-html-sinks).

## Server Actions and Request Handlers

Request bodies and form data arrive from arbitrary clients, so the handler's parameter types describe intent, not what actually shows up at runtime.

**Guidelines:**

- MUST flag a Critical when a new request handler reads a JSON body, form data, or the request URL without a schema (or equivalent runtime check) validating the parsed shape before use.
- MUST flag a Critical when a new server-side callable invoked from the client accepts arguments without runtime validation, regardless of static types.
- MUST flag a Major when a request handler or server-side callable returns data-layer records directly without first parsing them through the appropriate schema. Direct return leaks fields the consumer did not request and may include non-public fields.

## Data Layer

Stored records drift from the code's expectations — schema migrations, older writes, and hand-edited rows all produce shapes the static types no longer describe.

**Guidelines:**

- MUST flag a Critical when a new data-access function does not run a schema `parse(…)` or `safeParse(…)` on the result before returning. The project's pattern is to define a schema transform per record shape and parse before return.
- MUST flag a Critical when a data-layer query filter is built by string concatenation, template literal, or anything other than the data layer's typed/parameterized query interface. The typed filter interface IS the safe boundary; building it dynamically with untrusted keys is the injection-equivalent path.

## Failed Parses

The boundary contract determines the response. An optional diagnostic selector can define absent or malformed input as “off” and stay quiet. A required stored record that fails validation signals corruption even when the application can serve a fallback.

**Guidelines:**

- MUST judge a quiet default or rejection against the input contract. Flag a Major if unexpected corruption is discarded before a fixed classification reaches an authorized investigation channel or, when none is available, the responsible caller as a typed failure.
- MUST inspect a failure diagnostic for a bounded set of schema-owned path labels and fixed operation and reason codes, such as `load_profile` and `invalid_record`. Flag raw identifiers, dynamic keys, input values, issue messages, flattened errors or an unbounded list of labels.
- MUST verify that an unreadable consent policy keeps forwarding disabled while preserving application recovery. The policy failure can reach an independently authorized local channel or the responsible caller as a typed `consent_unreadable` result. Check [diagnostic destinations](./privacy-and-exposure.md#diagnostic-destinations) before approving attached error context.

## Rendering Pipeline Inputs

When a change feeds authored content into a renderer that parses markup or custom nodes, check its source even if the pipeline itself is unchanged.

**Guidelines:**

- MUST flag a Critical when a new code path passes user-supplied content into the rendering pipeline without going through the sanctioned content loader (which loads from the trusted data layer, never the filesystem or arbitrary HTTP). The pipeline assumes its input came from the trusted source.
- MUST flag a Major when a new custom render node or transform reads attribute values without validating them — the established pattern validates parseable inputs (e.g., `URL.canParse(href)`) before constructing the node.

## File Uploads

An uploaded file is attacker-controlled bytes the server stores and later serves back, so type and filename restrictions are what separate an image host from a malware host.

**Guidelines:**

- MUST flag a Critical when a new upload-accepting resource lacks a content-type (MIME) filter when the resource accepts user-uploaded files. The established pattern restricts accepted types — match it.
- MUST flag a Major when a new upload resource does not enforce filename sanitization. The established upload hooks rewrite the uploaded filename to a generated, safe name (e.g., `${uuid}.${ext}`) — match the pattern.
