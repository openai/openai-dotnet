using System;
using System.Collections;
using System.Collections.Generic;
using System.Runtime.CompilerServices;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI;

internal static class IEnumerableExtensions
{
    // Validate uncounted inputs during enumeration. Probing them with a separate
    // enumerator can consume the first item of a single-pass sequence.
    public static IEnumerable<T> RequireNonEmpty<T>(this IEnumerable<T> source, string paramName)
    {
        Argument.AssertNotNull(source, paramName);

        const string emptyMessage = "Value cannot be an empty collection.";
        return source switch
        {
            ICollection<T> { Count: 0 } or ICollection { Count: 0 } => throw new ArgumentException(emptyMessage, paramName),
            ICollection<T> or ICollection => source,
            _ => Enumerate(source, paramName)
        };

        static IEnumerable<T> Enumerate(IEnumerable<T> items, string name)
        {
            using IEnumerator<T> enumerator = items.GetEnumerator();
            if (!enumerator.MoveNext())
            {
                throw new ArgumentException(emptyMessage, name);
            }

            do
            {
                yield return enumerator.Current;
            }
            while (enumerator.MoveNext());
        }
    }

    public static async IAsyncEnumerable<T> ToAsyncEnumerable<T>(this IEnumerable<T> enumerable, [EnumeratorCancellation] CancellationToken cancellationToken)
    {
        foreach (T item in enumerable)
        {
            await Task.Delay(0, cancellationToken).ConfigureAwait(false);
            yield return item;
        }
    }
}
