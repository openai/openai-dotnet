using Microsoft.ClientModel.TestFramework.Mocks;
using NUnit.Framework;
using System;
using System.ClientModel;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net.ServerSentEvents;
using System.Text;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Tests.Utility;

/// <summary>
/// Tests for the shared SSE collection types that back every streaming API.
/// </summary>
/// <remarks>
/// These exercise the multi-value deserializer shape directly. The single-value
/// overloads cannot reach the behavior under test, because
/// <c>DeserializeSseToSingleViaJson</c> wraps its result in a one-element
/// collection and therefore always produces exactly one update per event.
/// </remarks>
[Parallelizable(ParallelScope.All)]
[Category("Smoke")]
public class SseUpdateCollectionTests
{
    private const string UnknownEventType = "unknown";

    // A modeled event that yields one update, then an event the deserializer does not
    // recognize and maps to an empty sequence, then a second modeled event, then the
    // terminal event. Each event needs its own trailing blank line, otherwise the
    // parser never dispatches it.
    private const string StreamContent =
        "event: modeled\ndata: {\"value\":\"A\"}\n\n" +
        "event: " + UnknownEventType + "\ndata: {\"value\":\"skipped\"}\n\n" +
        "event: modeled\ndata: {\"value\":\"B\"}\n\n" +
        "data: [DONE]\n\n";

    [Test]
    public void EventWithNoUpdatesDoesNotEndTheStream()
    {
        SseUpdateCollection<string> collection = new(
            CreatePage,
            DeserializeEvent,
            CancellationToken.None);

        Assert.That(collection.ToList(), Is.EqualTo(new[] { "A", "B" }));
    }

    [Test]
    public async Task EventWithNoUpdatesDoesNotEndTheStreamAsync()
    {
        AsyncSseUpdateCollection<string> collection = new(
            () => Task.FromResult(CreatePage()),
            DeserializeEvent,
            CancellationToken.None);

        List<string> updates = [];

        await foreach (string update in collection)
        {
            updates.Add(update);
        }

        Assert.That(updates, Is.EqualTo(new[] { "A", "B" }));
    }

    // A run of events that yield no updates, so that the skip loop stays inside a single
    // MoveNext call across several events.
    private const string StreamContentWithConsecutiveUnknownEvents =
        "event: modeled\ndata: {\"value\":\"A\"}\n\n" +
        "event: " + UnknownEventType + "\ndata: {\"value\":\"skipped\"}\n\n" +
        "event: " + UnknownEventType + "\ndata: {\"value\":\"skipped\"}\n\n" +
        "event: modeled\ndata: {\"value\":\"B\"}\n\n" +
        "data: [DONE]\n\n";

    [Test]
    public void SkippingEventsWithNoUpdatesObservesCancellation()
    {
        using CancellationTokenSource source = new();

        SseUpdateCollection<string> collection = new(
            () => CreatePage(StreamContentWithConsecutiveUnknownEvents),
            item => DeserializeEventAndCancelOnUnknown(item, source),
            source.Token);

        using IEnumerator<string> enumerator = collection.GetEnumerator();

        Assert.That(enumerator.MoveNext(), Is.True);
        Assert.That(enumerator.Current, Is.EqualTo("A"));

        // The token is canceled while the second call is already inside the skip loop.
        Assert.Throws<OperationCanceledException>(() => enumerator.MoveNext());
    }

    [Test]
    public void SkippingEventsWithNoUpdatesObservesCancellationAsync()
    {
        using CancellationTokenSource source = new();

        AsyncSseUpdateCollection<string> collection = new(
            () => Task.FromResult(CreatePage(StreamContentWithConsecutiveUnknownEvents)),
            item => DeserializeEventAndCancelOnUnknown(item, source),
            source.Token);

        Assert.That(
            async () =>
            {
                await foreach (string update in collection)
                {
                    Assert.That(update, Is.EqualTo("A"));
                }
            },
            Throws.TypeOf<OperationCanceledException>());
    }

    // The terminal event is the next frame after the one that cancels, so the parser has it
    // buffered and can return it without another read.
    private const string StreamContentUnknownThenTerminal =
        "event: modeled\ndata: {\"value\":\"A\"}\n\n" +
        "event: " + UnknownEventType + "\ndata: {\"value\":\"skipped\"}\n\n" +
        "data: [DONE]\n\n";

    [Test]
    public void CancellationIsNotOvertakenByABufferedTerminalEvent()
    {
        using CancellationTokenSource source = new();

        SseUpdateCollection<string> collection = new(
            () => CreatePage(StreamContentUnknownThenTerminal),
            item => DeserializeEventAndCancelOnUnknown(item, source),
            source.Token);

        using IEnumerator<string> enumerator = collection.GetEnumerator();

        Assert.That(enumerator.MoveNext(), Is.True);
        Assert.Throws<OperationCanceledException>(() => enumerator.MoveNext());
    }

    [Test]
    public void CancellationIsNotOvertakenByABufferedTerminalEventAsync()
    {
        using CancellationTokenSource source = new();

        AsyncSseUpdateCollection<string> collection = new(
            () => Task.FromResult(CreatePage(StreamContentUnknownThenTerminal)),
            item => DeserializeEventAndCancelOnUnknown(item, source),
            source.Token);

        // Without the check ahead of the read, the buffered terminal event is reached first
        // and enumeration ends normally having produced only "A".
        Assert.That(
            async () =>
            {
                await foreach (string update in collection)
                {
                    Assert.That(update, Is.EqualTo("A"));
                }
            },
            Throws.TypeOf<OperationCanceledException>());
    }

    [Test]
    public void CancellationDoesNotWaitForTheNextEvent()
    {
        using CancellationTokenSource source = new();
        using ManualResetEventSlim neverSignaled = new(initialState: false);

        // The stream serves the first two events and then blocks forever, standing in for a
        // server that has gone quiet. Cancellation has to be seen without another event.
        Stream content = new BlockingStream(
            Encoding.UTF8.GetBytes(
                "event: modeled\ndata: {\"value\":\"A\"}\n\n" +
                "event: " + UnknownEventType + "\ndata: {\"value\":\"skipped\"}\n\n"),
            neverSignaled);

        MockPipelineResponse response = new(200, "OK") { ContentStream = content };

        SseUpdateCollection<string> collection = new(
            () => ClientResult.FromResponse(response),
            item => DeserializeEventAndCancelOnUnknown(item, source),
            source.Token);

        using IEnumerator<string> enumerator = collection.GetEnumerator();
        Assert.That(enumerator.MoveNext(), Is.True);

        Task<Exception> attempt = Task.Run(() =>
        {
            try
            {
                enumerator.MoveNext();

                return (Exception)null;
            }
            catch (Exception ex)
            {
                return ex;
            }
        });

        Assert.That(attempt.Wait(TimeSpan.FromSeconds(10)), Is.True,
            "MoveNext blocked on a read instead of observing the canceled token.");
        Assert.That(attempt.Result, Is.InstanceOf<OperationCanceledException>());
    }

    [TestCase("eof")]
    [TestCase("error")]
    [TestCase("done")]
    [TestCase("canceled")]
    public void CancellationInterruptsAnOutstandingRead(string readOnClose)
    {
        using CancellationTokenSource source = new();
        using ManualResetEventSlim reading = new();
        using ManualResetEventSlim release = new();
        BlockingStream stream = new("data: {\"value\":\"A\"}\n\n"u8.ToArray(), release, reading, readOnClose);
        int sends = 0;
        SseUpdateCollection<string> collection = new(
            () =>
            {
                sends++;
                return CreatePage(stream);
            },
            DeserializeEvent,
            source.Token);

        using IEnumerator<string> enumerator = collection.GetEnumerator();
        Assert.That(enumerator.MoveNext(), Is.True);
        Assert.That(enumerator.Current, Is.EqualTo("A"));

        Task<bool> read = Task.Run(() => enumerator.MoveNext());
        try
        {
            Assert.That(reading.Wait(TimeSpan.FromSeconds(10)), Is.True);
            source.Cancel();
            var error = Assert.Catch<OperationCanceledException>(
                () => read.WaitAsync(TimeSpan.FromSeconds(10)).GetAwaiter().GetResult());
            Assert.That(error.CancellationToken, Is.EqualTo(source.Token));
            if (readOnClose == "canceled")
            {
                Assert.That(error.InnerException, Is.InstanceOf<TaskCanceledException>());
            }
            Assert.That(stream.Disposals, Is.EqualTo(1));
            Assert.That(sends, Is.EqualTo(1));
        }
        finally
        {
            release.Set();
        }
    }

    [TestCase(true)]
    [TestCase(false)]
    public void OverlappingReadBetweenFragmentsReportsCancellationOnlyWhenRequested(bool cancel)
    {
        using CancellationTokenSource source = new();
        using ManualResetEventSlim release = new(initialState: true);
        NotSupportedException readError = new("Another read is pending.");
        BlockingStream stream = new("data: {\"value\":"u8.ToArray(), release)
        {
            OnReadPastContent = () =>
            {
                if (cancel)
                {
                    source.Cancel();
                }

                throw readError;
            }
        };
        SseUpdateCollection<string> collection = new(() => CreatePage(stream), DeserializeEvent, source.Token);

        if (cancel)
        {
            var error = Assert.Throws<OperationCanceledException>(() => collection.ToList());
            Assert.That(error.CancellationToken, Is.EqualTo(source.Token));
            Assert.That(error.InnerException, Is.SameAs(readError));
        }
        else
        {
            Assert.That(Assert.Throws<NotSupportedException>(() => collection.ToList()), Is.SameAs(readError));
        }

        Assert.That(stream.Disposals, Is.EqualTo(1));
    }

    [Test]
    public void TransportCancellationDoesNotImplyCallerCancellation()
    {
        using CancellationTokenSource source = new();
        using ManualResetEventSlim release = new(initialState: true);
        BlockingStream stream = new([], release, readOnClose: "canceled");
        SseUpdateCollection<string> collection = new(() => CreatePage(stream), DeserializeEvent, source.Token);

        var error = Assert.Throws<TaskCanceledException>(() => collection.ToList());
        Assert.That(error.CancellationToken, Is.EqualTo(CancellationToken.None));
        Assert.That(stream.Disposals, Is.EqualTo(1));
    }

    [Test]
    public void CancellationWhilePausedReportsCloseFailureToTheReader()
    {
        using CancellationTokenSource source = new();
        FaultStream stream = new(StreamContent, "dispose");
        SseUpdateCollection<string> collection = new(
            () => CreatePage(stream),
            DeserializeEvent,
            source.Token);

        using IEnumerator<string> enumerator = collection.GetEnumerator();
        Assert.That(enumerator.MoveNext(), Is.True);
        source.Cancel();
        Assert.That(stream.Disposals, Is.EqualTo(1));
        var error = Assert.Throws<OperationCanceledException>(() => enumerator.MoveNext());
        Assert.That(error.CancellationToken, Is.EqualTo(source.Token));
        Assert.That(error.InnerException, Is.InstanceOf<IOException>());
        Assert.That(stream.Disposals, Is.EqualTo(1));
    }

    [TestCase(false, "send")]
    [TestCase(true, "send")]
    [TestCase(false, "read")]
    [TestCase(true, "read")]
    [TestCase(false, "deserialize")]
    [TestCase(true, "deserialize")]
    [TestCase(false, "cancel")]
    [TestCase(true, "cancel")]
    [TestCase(false, "dispose")]
    [TestCase(true, "dispose")]
    public void FailuresDisposeOpenedResponses(bool useAsync, string phase)
    {
        using var cancellation = new CancellationTokenSource();
        var stream = new FaultStream(StreamContent, phase);
        ClientResult Send()
        {
            if (phase == "send")
            {
                throw new IOException("send");
            }

            if (phase == "cancel")
            {
                cancellation.Cancel();
            }

            return ClientResult.FromResponse(new MockPipelineResponse(200) { ContentStream = stream });
        }
        IEnumerable<string> Deserialize(SseItem<byte[]> item)
        {
            if (phase == "deserialize")
            {
                throw new IOException("deserialize");
            }

            return DeserializeEvent(item);
        }

        if (useAsync)
        {
            var collection = new AsyncSseUpdateCollection<string>(() => Task.FromResult(Send()), Deserialize, cancellation.Token);
            Assert.That(async () =>
            {
                await foreach (var update in collection)
                {
                }
            }, Throws.Exception);
        }
        else
        {
            var collection = new SseUpdateCollection<string>(Send, Deserialize, cancellation.Token);
            Assert.That(() => collection.ToList(), Throws.Exception);
        }

        Assert.That(stream.Disposals, Is.EqualTo(phase == "send" ? 0 : 1));
    }

    [TestCase(false, false, false)]
    [TestCase(false, false, true)]
    [TestCase(false, true, false)]
    [TestCase(false, true, true)]
    [TestCase(true, false, false)]
    [TestCase(true, false, true)]
    [TestCase(true, true, false)]
    [TestCase(true, true, true)]
    public async Task RawPageHandoffPreservesCallerOwnership(bool useAsync, bool consumeBody, bool disposeEarly)
    {
        var stream = new FaultStream(StreamContent, "");
        var page = ClientResult.FromResponse(new MockPipelineResponse(200) { ContentStream = stream });

        if (useAsync)
        {
            var collection = new AsyncSseUpdateCollection<string>(() => Task.FromResult(page), DeserializeEvent, CancellationToken.None);
            await using var enumerator = collection.GetRawPagesAsync().GetAsyncEnumerator();
            Assert.That(await enumerator.MoveNextAsync(), Is.True);
            Assert.That(enumerator.Current, Is.SameAs(page));

            if (consumeBody)
            {
                await stream.CopyToAsync(Stream.Null);
            }

            if (!disposeEarly)
            {
                Assert.That(await enumerator.MoveNextAsync(), Is.False);
            }
        }
        else
        {
            var collection = new SseUpdateCollection<string>(() => page, DeserializeEvent, CancellationToken.None);
            using var enumerator = collection.GetRawPages().GetEnumerator();
            Assert.That(enumerator.MoveNext(), Is.True);
            Assert.That(enumerator.Current, Is.SameAs(page));

            if (consumeBody)
            {
                stream.CopyTo(Stream.Null);
            }

            if (!disposeEarly)
            {
                Assert.That(enumerator.MoveNext(), Is.False);
            }
        }

        Assert.That(stream.Disposals, Is.Zero);

        if (!consumeBody)
        {
            Assert.That(stream.Position, Is.Zero);
            stream.CopyTo(Stream.Null);
        }

        Assert.That(stream.Position, Is.EqualTo(stream.Length));
        page.GetRawResponse().Dispose();
        Assert.That(stream.Disposals, Is.EqualTo(1));
    }

    private sealed class FaultStream(string content, string phase) : Stream
    {
        private readonly MemoryStream _inner = new(Encoding.UTF8.GetBytes(content));

        public int Disposals { get; private set; }

        public override int Read(byte[] buffer, int offset, int count)
            => phase == "read" ? throw new IOException("read") : _inner.Read(buffer, offset, count);

        public override int Read(Span<byte> buffer)
            => phase == "read" ? throw new IOException("read") : _inner.Read(buffer);

        public override Task<int> ReadAsync(byte[] buffer, int offset, int count, CancellationToken cancellationToken)
            => ReadAsync(buffer.AsMemory(offset, count), cancellationToken).AsTask();

        public override async ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default)
        {
            await Task.Yield();

            if (phase == "read")
            {
                throw new IOException("read");
            }

            return await _inner.ReadAsync(buffer, cancellationToken);
        }

        public override bool CanRead => true;

        public override bool CanSeek => false;

        public override bool CanWrite => false;

        public override long Length => _inner.Length;

        public override long Position
        {
            get => _inner.Position;
            set => throw new NotSupportedException();
        }

        public override void Flush() => throw new NotSupportedException();

        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();

        public override void SetLength(long value) => throw new NotSupportedException();

        public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();

        protected override void Dispose(bool disposing)
        {
            Disposals++;
            _inner.Dispose();
            base.Dispose(disposing);

            if (phase == "dispose")
            {
                throw new IOException("dispose");
            }
        }
    }

    /// <summary>
    /// Serves <paramref name="content"/> once and then blocks until the gate is set.
    /// </summary>
    private sealed class BlockingStream(
        byte[] content, ManualResetEventSlim gate, ManualResetEventSlim reading = null, string readOnClose = "eof") : Stream
    {
        private int _position;

        public int Disposals { get; private set; }

        public Action OnReadPastContent { get; init; }

        public override int Read(byte[] buffer, int offset, int count)
        {
            ReadOnlySpan<byte> remaining;
            if (_position < content.Length)
            {
                remaining = content.AsSpan(_position);
            }
            else
            {
                OnReadPastContent?.Invoke();
                reading?.Set();
                gate.Wait();
                remaining = readOnClose switch
                {
                    "error" => throw new IOException("Stream closed during read."),
                    "canceled" => throw new TaskCanceledException("Transport canceled the read."),
                    "done" => "data: [DONE]\n\n"u8.Slice(_position - content.Length),
                    _ => ReadOnlySpan<byte>.Empty,
                };
            }

            int copied = Math.Min(count, remaining.Length);
            remaining.Slice(0, copied).CopyTo(buffer.AsSpan(offset, count));
            _position += copied;
            return copied;
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                Disposals++;
                if (reading is not null)
                {
                    gate.Set();
                }
            }
            base.Dispose(disposing);
        }

        public override bool CanRead => true;

        public override bool CanSeek => false;

        public override bool CanWrite => false;

        public override long Length => throw new NotSupportedException();

        public override long Position
        {
            get => _position;
            set => throw new NotSupportedException();
        }

        public override void Flush()
        {
        }

        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();

        public override void SetLength(long value) => throw new NotSupportedException();

        public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();
    }

    private static IEnumerable<string> DeserializeEventAndCancelOnUnknown(
        SseItem<byte[]> item,
        CancellationTokenSource source)
    {
        if (item.EventType == UnknownEventType)
        {
            source.Cancel();
        }

        return DeserializeEvent(item);
    }

    private static IEnumerable<string> DeserializeEvent(SseItem<byte[]> item)
    {
        if (item.EventType == UnknownEventType)
        {
            return [];
        }

        using JsonDocument document = JsonDocument.Parse(item.Data);

        return [document.RootElement.GetProperty("value").GetString()!];
    }

    private static ClientResult CreatePage() => CreatePage(StreamContent);

    private static ClientResult CreatePage(string content)
        => CreatePage(new MemoryStream(Encoding.UTF8.GetBytes(content)));

    private static ClientResult CreatePage(Stream content)
    {
        MockPipelineResponse response = new(200, "OK")
        {
            ContentStream = content,
        };

        return ClientResult.FromResponse(response);
    }
}
