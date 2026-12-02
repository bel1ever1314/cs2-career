namespace BotAimImprover;

internal static class PawnBotSchema
{
    internal static void EnsureAvailable(Func<string, string, short> schemaOffset)
    {
        Resolve(schemaOffset);
        foreach (string field in new[] { "m_targetSpot", "m_enemy", "m_isEnemyVisible" })
            if (schemaOffset("CCSBot", field) <= 0)
                throw new InvalidOperationException($"CCSBot::{field} schema field is unavailable; aim hook not installed.");
    }

    internal static int Resolve(Func<string, string, short> schemaOffset)
    {
        int offset = schemaOffset("CCSPlayerPawn", "m_pBot");
        if (offset <= 0)
            throw new InvalidOperationException("CCSPlayerPawn::m_pBot schema field is unavailable; aim hook not installed.");
        return offset;
    }
}
