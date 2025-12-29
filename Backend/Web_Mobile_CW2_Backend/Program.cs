using System.Text;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Web_Mobile_CW2_Backend;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
builder.Services.AddOpenApi();

// Use connection string from configuration
var connectionString = builder.Configuration.GetConnectionString("DefaultConnection") 
                       ?? "Host=localhost;Port=5432;Database=ShangriLa;Username=postgres;Password=ShangriLa;";

builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseNpgsql(connectionString));

builder.Services.AddControllers();

builder.WebHost.ConfigureKestrel(options =>
{
    options.ListenAnyIP(8082);
    options.ListenAnyIP(8083);
});

builder.Services.AddAuthentication("Bearer")
    .AddJwtBearer("Bearer", options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidIssuer = "MyShangriLaApp",
            ValidAudience = "MyShangriLaApp",
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes("qhpbbnyfqvuofybzulerxxsfhaizprnyjafhajkghu4uytaiuworhbfnmhcdjshbhjewtbhmsbbhfaefhnmnsdbnbsg"))
        };
    });

var app = builder.Build();


// Apply migrations automatically on startup
using (var scope = app.Services.CreateScope())
{
    var dbContext = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    await SeedData.Initialize(dbContext);
    try
    {
        dbContext.Database.Migrate();
        Console.WriteLine("Database migration completed successfully.");
    }
    catch (Exception ex)
    {
        Console.WriteLine($"Database migration failed: {ex.Message}");
    }
}





app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

app.Run();